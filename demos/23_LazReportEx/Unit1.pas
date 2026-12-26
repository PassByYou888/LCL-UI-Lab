unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, DB, BufDataset, LR_Class, LR_DBSet, LR_View, LR_E_HTM;

type
  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    LabelHint: TLabel;
    BtnPreview: TButton;
    BtnReload: TButton;
    BtnExport: TButton;
    BtnFit: TButton;
    StatusBar1: TStatusBar;
    frPreview1: TfrPreview;
    frDBDataSet1: TfrDBDataSet;
    frReport1: TfrReport;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnPreviewClick(Sender: TObject);
    procedure BtnReloadClick(Sender: TObject);
    procedure BtnExportClick(Sender: TObject);
    procedure BtnFitClick(Sender: TObject);
    procedure frReport1GetValue(const ParName: string; var ParValue: Variant);
  private
    FReady: Boolean;
    FState: Integer;
    FTotalLabs: Integer;
    FTotalShots: Integer;
    FRows: Integer;
    FBuf: TBufDataset;
    FExportFile: string;
    procedure AddRow(const ADept, AOwner: string; ALabs, AShots: Integer);
    procedure FillData(ARound: Integer);
    procedure RenderReport;
    procedure ExportHtml;
    procedure UpdateStatus(const AText, AExtra: string);
    procedure ApplyState(AState: Integer);
    function SelectedState: Integer;
    function ReportFile: string;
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

function TForm1.ReportFile: string;
var
  Dir: string;
begin
  Dir := ExtractFilePath(ParamStr(0));
  Result := Dir + 'report23.lrf';
  if FileExists(Result) then Exit;
  Result := ExpandFileName(Dir + '..\demos\23_LazReportEx\report23.lrf');
  if FileExists(Result) then Exit;
  Result := ExpandFileName(Dir + '..\..\23_LazReportEx\report23.lrf');
end;

procedure TForm1.AddRow(const ADept, AOwner: string; ALabs, AShots: Integer);
begin
  FBuf.Append;
  FBuf.FieldByName('DEPT').AsString := ADept;
  FBuf.FieldByName('OWNER').AsString := AOwner;
  FBuf.FieldByName('LABS').AsInteger := ALabs;
  FBuf.FieldByName('SHOTS').AsInteger := AShots;
  FBuf.Post;
end;

procedure TForm1.FillData(ARound: Integer);
begin
  FBuf.Close;
  FBuf.CreateDataset;
  FTotalLabs := 0;
  FTotalShots := 0;
  if ARound = 1 then
  begin
    AddRow('基础与列表控件', 'UI 组', 1, 3);
    AddRow('表格与图表', '数据组', 2, 6);
    AddRow('编辑器与代码', 'SynEdit 组', 3, 12);
    AddRow('停靠与布局', '框架组', 2, 7);
    AddRow('自绘与绘图', '绘图组', 4, 12);
    AddRow('报表与打印', '文档组', 1, 3);
  end
  else
  begin
    AddRow('基础与列表控件', 'UI 组', 1, 3);
    AddRow('表格与图表', '数据组', 2, 6);
    AddRow('编辑器与代码', 'SynEdit 组', 3, 12);
    AddRow('停靠与布局', '框架组', 2, 7);
    AddRow('自绘与绘图', '绘图组', 4, 12);
    AddRow('报表与打印', '文档组', 1, 3);
    AddRow('拖放与虚拟列表', '交互组', 2, 9);
    AddRow('系统集成', '平台组', 1, 3);
  end;
  FRows := 0;
  FBuf.First;
  while not FBuf.EOF do
  begin
    Inc(FRows);
    Inc(FTotalLabs, FBuf.FieldByName('LABS').AsInteger);
    Inc(FTotalShots, FBuf.FieldByName('SHOTS').AsInteger);
    FBuf.Next;
  end;
  FBuf.First;
end;

procedure TForm1.frReport1GetValue(const ParName: string; var ParValue: Variant);
begin
  if SameText(ParName, 'SUM_LABS') then
    ParValue := FTotalLabs
  else if SameText(ParName, 'SUM_SHOTS') then
    ParValue := FTotalShots
  else if SameText(ParName, 'REPORT_TIME') then
    ParValue := FormatDateTime('hh:nn:ss', Now);
end;

procedure TForm1.RenderReport;
var ok: Boolean;
begin
  frReport1.Preview := frPreview1;
  ok := frReport1.PrepareReport;
  if not ok then
  begin
    UpdateStatus('报表准备失败', '请检查 report23.lrf 是否存在且数据源已打开');
    Exit;
  end;
  frReport1.Preview := frPreview1;
  frReport1.ShowReport;
end;

procedure TForm1.UpdateStatus(const AText, AExtra: string);
begin
  StatusBar1.Panels[0].Text := AText;
  StatusBar1.Panels[1].Text := Format('行数=%d · 实验=%d · 截图=%d', [FRows, FTotalLabs, FTotalShots]);
  StatusBar1.Panels[2].Text := AExtra;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FExportFile := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'lcl_lab23_report.html';
  if not FileExists(ReportFile) then
  begin
    UpdateStatus('缺少报表模板 report23.lrf', ReportFile);
    Exit;
  end;
  frReport1.LoadFromFile(ReportFile);
  FBuf := TBufDataset.Create(Self);
  FBuf.Name := 'BufDataset1';
  frDBDataSet1.DataSet := FBuf;
  FBuf.FieldDefs.Clear;
  FBuf.FieldDefs.Add('DEPT', ftString, 32);
  FBuf.FieldDefs.Add('OWNER', ftString, 24);
  FBuf.FieldDefs.Add('LABS', ftInteger, 0);
  FBuf.FieldDefs.Add('SHOTS', ftInteger, 0);
  FBuf.Close;
  FBuf.CreateDataset;
  FReady := True;
  UpdateStatus('报表模板已加载', ExtractFileName(ReportFile));
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  if FReady then
    ApplyState(SelectedState);
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  FState := AState;
  case FState of
    1:
      begin
        FillData(1);
        RenderReport;
        frPreview1.Zoom := 100;
        UpdateStatus('状态 1：加载 6 行数据并生成内嵌预览', '缩放 100%');
      end;
    2:
      begin
        FillData(2);
        RenderReport;
        frPreview1.PageWidth;
        UpdateStatus('状态 2：刷新为 8 行数据后重新生成报表', '缩放 PageWidth');
      end;
    3:
      begin
        FillData(1);
        RenderReport;
        frPreview1.Zoom := 100;
        ExportHtml;
        UpdateStatus('状态 3：导出 HTML', FExportFile);
      end;
    4:
      begin
        FillData(2);
        RenderReport;
        frPreview1.OnePage;
        UpdateStatus('状态 4：单页适配 OnePage 查看整张报表', '缩放 OnePage');
      end;
  end;
end;

procedure TForm1.BtnPreviewClick(Sender: TObject);
begin
  FillData(1);
  RenderReport;
  frPreview1.Zoom := 100;
  UpdateStatus('点击“生成预览”：6 行数据已渲染', '缩放 100%');
end;

procedure TForm1.BtnReloadClick(Sender: TObject);
begin
  FillData(2);
  RenderReport;
  frPreview1.PageWidth;
  UpdateStatus('点击“刷新数据”：8 行数据已重新渲染', '缩放 PageWidth');
end;

procedure TForm1.ExportHtml;
begin
  if not frReport1.PrepareReport then
  begin
    UpdateStatus('导出失败：报表准备失败', FExportFile);
    Exit;
  end;
  frReport1.Preview := nil;
  frReport1.ExportTo(TfrHTMExportFilter, FExportFile);
  frReport1.Preview := frPreview1;
  frReport1.ShowReport;
end;

procedure TForm1.BtnExportClick(Sender: TObject);
begin
  ExportHtml;
  UpdateStatus('点击“导出 HTML”：已写出文件', FExportFile);
end;

procedure TForm1.BtnFitClick(Sender: TObject);
begin
  frPreview1.PageWidth;
  UpdateStatus('点击“适合宽度”：PageWidth', 'TfrPreview.PageWidth');
end;

end.