unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  Grids, ValEdit, StdCtrls, LCLType;

type
  TForm1 = class(TForm)
    HeaderControl1: THeaderControl;
    StatusBar1: TStatusBar;
    PanelRight: TPanel;
    ValueListEditor1: TValueListEditor;
    GroupBoxThreshold: TGroupBox;
    LabelThreshold: TLabel;
    TrackBar1: TTrackBar;
    ProgressBar1: TProgressBar;
    LabelProgress: TLabel;
    LabelHint: TLabel;
    Grid1: TStringGrid;
    TimerInit: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure HeaderControl1SectionClick(HeaderControl: TCustomHeaderControl; Section: THeaderSection);
    procedure HeaderControl1SectionResize(HeaderControl: TCustomHeaderControl; Section: THeaderSection);
    procedure TrackBar1Change(Sender: TObject);
    procedure ValueListEditor1GetPickList(Sender: TObject; const KeyName: string; Values: TStrings);
    procedure ValueListEditor1StringsChange(Sender: TObject);
    procedure ValueListEditor1Validate(Sender: TObject; ACol, ARow: Longint;
      const KeyName, KeyValue: string);
    procedure Grid1DrawCell(Sender: TObject; ACol, ARow: Integer; Rect: TRect; State: TGridDrawState);
    procedure Grid1SelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
    procedure Grid1SetEditText(Sender: TObject; ACol, ARow: Integer; const Value: string);
    procedure Grid1EditingDone(Sender: TObject);
    procedure TimerInitTimer(Sender: TObject);
  private
    FThreshold: Integer;
    FInitialized: Boolean;
    FState: Integer;
    FNames: array of string;
    FKinds: array of string;
    FWeights: array of Integer;
    FProgress: array of Integer;
    FStatus: array of string;
    procedure InitGridData;
    procedure InitValueList;
    procedure RefreshHeader;
    procedure UpdateStatus(const AMsg: string);
    function SelectedState: Integer;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

procedure DrawCellText(C: TCanvas; const S: string; const R: TRect; AAlign: TAlignment);
var
  X, Y: Integer;
begin
  C.Brush.Style := bsClear;
  case AAlign of
    taCenter: X := R.Left + ((R.Right - R.Left) - C.TextWidth(S)) div 2;
    taRightJustify: X := R.Right - C.TextWidth(S) - 6;
  else
    X := R.Left + 6;
  end;
  Y := R.Top + ((R.Bottom - R.Top) - C.TextHeight(S)) div 2;
  C.TextRect(R, X, Y, S);
  C.Brush.Style := bsSolid;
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

procedure TForm1.InitGridData;
var
  i: Integer;
begin
  SetLength(FNames, 8);
  SetLength(FKinds, 8);
  SetLength(FWeights, 8);
  SetLength(FProgress, 8);
  SetLength(FStatus, 8);

  FNames[0] := '数据导入';   FKinds[0] := 'IO';     FWeights[0] := 30; FProgress[0] := 100; FStatus[0] := '已完成';
  FNames[1] := '语法解析';   FKinds[1] := 'Parser'; FWeights[1] := 55; FProgress[1] := 75;  FStatus[1] := '进行中';
  FNames[2] := '类型检查';   FKinds[2] := 'Pass';   FWeights[2] := 45; FProgress[2] := 40;  FStatus[2] := '进行中';
  FNames[3] := '代码生成';   FKinds[3] := 'Backend'; FWeights[3] := 80; FProgress[3] := 15; FStatus[3] := '阻塞';
  FNames[4] := '单元测试';   FKinds[4] := 'QA';     FWeights[4] := 60; FProgress[4] := 90;  FStatus[4] := '已完成';
  FNames[5] := '文档生成';   FKinds[5] := 'Docs';   FWeights[5] := 20; FProgress[5] := 55;  FStatus[5] := '进行中';
  FNames[6] := '打包发布';   FKinds[6] := 'Release'; FWeights[6] := 35; FProgress[6] := 0;  FStatus[6] := '阻塞';
  FNames[7] := '验收巡检';   FKinds[7] := 'QA';     FWeights[7] := 50; FProgress[7] := 65;  FStatus[7] := '进行中';

  Grid1.Cells[0, 0] := '指标名称';
  Grid1.Cells[1, 0] := '类型';
  Grid1.Cells[2, 0] := '权重';
  Grid1.Cells[3, 0] := '完成进度';
  Grid1.Cells[4, 0] := '状态';
  for i := 0 to High(FNames) do
  begin
    Grid1.Cells[0, i + 1] := FNames[i];
    Grid1.Cells[1, i + 1] := FKinds[i];
    Grid1.Cells[2, i + 1] := IntToStr(FWeights[i]);
    Grid1.Cells[3, i + 1] := IntToStr(FProgress[i]) + '%';
    Grid1.Cells[4, i + 1] := FStatus[i];
  end;
end;

procedure TForm1.InitValueList;
begin
  ValueListEditor1.TitleCaptions.Clear;
  ValueListEditor1.TitleCaptions.Add('配置项');
  ValueListEditor1.TitleCaptions.Add('值');
  ValueListEditor1.ItemProps['主题'].EditStyle := esPickList;
  ValueListEditor1.ItemProps['模式'].EditStyle := esPickList;
  ValueListEditor1.ItemProps['进度阈值'].KeyDesc := '0-100 的整数';
end;

procedure TForm1.RefreshHeader;
begin
  HeaderControl1.Sections[0].Text := Format('指标概览: %d 项', [Length(FNames)]);
  HeaderControl1.Sections[1].Text := Format('进度阈值: %d', [FThreshold]);
  HeaderControl1.Sections[3].Text := '点击表头/拖动分隔线测试事件';
end;

procedure TForm1.UpdateStatus(const AMsg: string);
begin
  StatusBar1.Panels[1].Text := AMsg;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FInitialized := False;
  FThreshold := 60;
  InitGridData;
  TrackBar1.Position := FThreshold;
  ProgressBar1.Position := FThreshold;
  LabelProgress.Caption := Format('当前阈值 %d%%，进度条同步显示 %d%%', [FThreshold, FThreshold]);
  RefreshHeader;
  FInitialized := True;
  StatusBar1.Panels[0].Text := 'StringGrid 单元格编辑 / 自绘进度条';
  UpdateStatus('就绪：点击表头、调整滑块或编辑单元格');
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  TimerInit.Enabled := True;
end;

procedure TForm1.TimerInitTimer(Sender: TObject);
begin
  TimerInit.Enabled := False;
  InitValueList;
  if FState = 2 then
  begin
    TrackBar1.Position := 85;
    TrackBar1Change(TrackBar1);
    Grid1.Col := 3;
    Grid1.Row := 4;
    Grid1.SetFocus;
    UpdateStatus('状态 2：阈值 85% / 选中“代码生成”行');
  end
  else if FState = 3 then
  begin
    ValueListEditor1.Strings.Values['主题'] := '森林绿';
    ValueListEditor1.Strings.Values['模式'] := '专家';
    Grid1.Cells[4, 4] := '已完成';
    Grid1.EditingDone;
    Grid1.Invalidate;
    RefreshHeader;
    UpdateStatus('状态 3：主题=森林绿 / 模式=专家 / “代码生成”改为已完成');
  end;
end;

procedure TForm1.HeaderControl1SectionClick(HeaderControl: TCustomHeaderControl;
  Section: THeaderSection);
begin
  UpdateStatus(Format('表头点击：第 %d 节「%s」', [Section.Index, Section.Text]));
end;

procedure TForm1.HeaderControl1SectionResize(HeaderControl: TCustomHeaderControl;
  Section: THeaderSection);
begin
  UpdateStatus(Format('表头拖动：第 %d 节宽度 = %d', [Section.Index, Section.Width]));
end;

procedure TForm1.TrackBar1Change(Sender: TObject);
begin
  FThreshold := TrackBar1.Position;
  ProgressBar1.Position := FThreshold;
  LabelProgress.Caption := Format('当前阈值 %d%%，进度条同步显示 %d%%', [FThreshold, FThreshold]);
  if FInitialized then
  begin
    ValueListEditor1.Strings.Values['进度阈值'] := IntToStr(FThreshold);
    RefreshHeader;
    Grid1.Invalidate;
    UpdateStatus(Format('阈值变化：%d%%（进度条与网格自绘同步）', [FThreshold]));
  end;
end;

procedure TForm1.ValueListEditor1GetPickList(Sender: TObject; const KeyName: string;
  Values: TStrings);
begin
  Values.Clear;
  if KeyName = '主题' then
  begin
    Values.Add('海洋蓝');
    Values.Add('森林绿');
    Values.Add('日落橙');
  end
  else if KeyName = '模式' then
  begin
    Values.Add('标准');
    Values.Add('专家');
    Values.Add('调试');
  end;
  UpdateStatus('按需提供下拉列表：' + KeyName);
end;

procedure TForm1.ValueListEditor1StringsChange(Sender: TObject);
begin
  UpdateStatus('ValueListEditor 内容变化（OnStringsChange）');
end;

procedure TForm1.ValueListEditor1Validate(Sender: TObject; ACol, ARow: Longint;
  const KeyName, KeyValue: string);
begin
  UpdateStatus(Format('校验：%s = %s (行 %d)', [KeyName, KeyValue, ARow]));
end;

procedure TForm1.Grid1DrawCell(Sender: TObject; ACol, ARow: Integer; Rect: TRect;
  State: TGridDrawState);
var
  C: TCanvas;
  S: string;
  P, BarW, TH: Integer;
  R, R2: TRect;
  Back: TColor;
  TextCol: TColor;
begin
  C := Grid1.Canvas;
  S := Grid1.Cells[ACol, ARow];
  R := Rect;
  TextCol := clWindowText;

  if ARow = 0 then
  begin
    C.Brush.Color := clBtnFace;
    C.FillRect(R);
    C.Font.Style := [fsBold];
    C.Font.Color := clWindowText;
    DrawCellText(C, S, R, taLeftJustify);
    C.Font.Style := [];
    Exit;
  end;

  if gdSelected in State then
  begin
    Back := clHighlight;
    TextCol := clHighlightText;
    C.Font.Color := TextCol;
  end
  else
  begin
    if odd(ARow) then
      Back := $00F5F5F5
    else
      Back := clWindow;
    C.Font.Color := clWindowText;
  end;

  C.Brush.Color := Back;
  C.FillRect(R);

  if ACol = 3 then
  begin
    P := StrToIntDef(StringReplace(S, '%', '', []), 0);
    R.Left := Rect.Left + 6;
    R.Right := Rect.Right - 6;
    R.Top := Rect.Top + 7;
    R.Bottom := Rect.Bottom - 7;
    C.Brush.Color := $00E8E8E8;
    C.FillRect(R);
    BarW := Round((R.Right - R.Left) * P / 100);
    if P >= FThreshold then
      C.Brush.Color := $0046A046
    else
      C.Brush.Color := $003399CC;
    R2.Left := R.Left;
    R2.Top := R.Top;
    R2.Bottom := R.Bottom;
    R2.Right := R.Left + BarW;
    C.FillRect(R2);
    C.Font.Color := clBlack;
    C.Font.Style := [fsBold];
    DrawCellText(C, S, Rect, taCenter);
    C.Font.Style := [];
    Exit;
  end;

  if ACol = 4 then
  begin
    if S = '已完成' then
    begin
      Back := $00D8F0D8;
      TextCol := $00206020;
    end
    else if S = '阻塞' then
    begin
      Back := $00D0D8FF;
      TextCol := clNavy;
    end
    else
    begin
      Back := $00D8F0FF;
      TextCol := clMaroon;
    end;
    C.Brush.Color := Back;
    C.FillRect(Rect);
    C.Font.Color := TextCol;
    DrawCellText(C, S, Rect, taLeftJustify);
    Exit;
  end;

  if (ACol = 2) then
    DrawCellText(C, S, Rect, taRightJustify)
  else
    DrawCellText(C, S, Rect, taLeftJustify);
end;

procedure TForm1.Grid1SelectCell(Sender: TObject; ACol, ARow: Integer;
  var CanSelect: Boolean);
begin
  if (not FInitialized) or (ARow < 1) or (ARow > Length(FNames)) then
    Exit;
  HeaderControl1.Sections[2].Text := Format('选中行: %s (行 %d, 列 %d)', [FNames[ARow - 1], ARow, ACol]);
  StatusBar1.Panels[0].Text := Format('当前单元格: [%d, %d] = %s', [ACol, ARow, Grid1.Cells[ACol, ARow]]);
  UpdateStatus(Format('选择单元格：行 %d / 列 %d', [ARow, ACol]));
end;

procedure TForm1.Grid1SetEditText(Sender: TObject; ACol, ARow: Integer;
  const Value: string);
begin
  if (ARow < 1) or (ARow > Length(FNames)) then
    Exit;
  if ACol = 4 then
    FStatus[ARow - 1] := Value
  else if ACol = 2 then
    FWeights[ARow - 1] := StrToIntDef(Value, FWeights[ARow - 1]);
  UpdateStatus(Format('单元格编辑：[%d,%d] = %s', [ACol, ARow, Value]));
end;

procedure TForm1.Grid1EditingDone(Sender: TObject);
begin
  Grid1.Invalidate;
  UpdateStatus('编辑完成（OnEditingDone）');
end;

end.