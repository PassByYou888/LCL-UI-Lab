unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, LCLType;

type

  { TForm1 }

  TForm1 = class(TForm)
    BtnInfo: TButton;
    BtnWarn: TButton;
    BtnCommand: TButton;
    BtnRadio: TButton;
    BtnProgress: TButton;
    BtnQuery: TButton;
    LabelTitle: TLabel;
    LabelHint: TLabel;
    LabelSection: TLabel;
    LabelTip: TLabel;
    LabelLog: TLabel;
    PanelTop: TPanel;
    PanelLeft: TPanel;
    PanelMain: TPanel;
    MemoLog: TMemo;
    StatusBar1: TStatusBar;
    TimerAuto: TTimer;
    TaskDialog1: TTaskDialog;
    procedure FormShow(Sender: TObject);
    procedure TimerAutoTimer(Sender: TObject);
    procedure BtnInfoClick(Sender: TObject);
    procedure BtnWarnClick(Sender: TObject);
    procedure BtnCommandClick(Sender: TObject);
    procedure BtnRadioClick(Sender: TObject);
    procedure BtnProgressClick(Sender: TObject);
    procedure BtnQueryClick(Sender: TObject);
    procedure TaskDialogButtonClicked(Sender: TObject; AModalResult: TModalResult; var ACanClose: Boolean);
    procedure TaskDialogRadioClicked(Sender: TObject);
    procedure TaskDialogTimer(Sender: TObject; TickCount: Cardinal; var Reset: Boolean);
  private
    FAutoState: Integer;
    FRunningAuto: Boolean;
    FProgress: Integer;
    procedure Log(const S: string);
    procedure ResetDialog;
    procedure ExecuteAndLog(const Scenario: string);
    procedure StartAutoState(AState: Integer);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.Log(const S: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + S);
  MemoLog.SelStart := MemoLog.GetTextLen;
  MemoLog.SelLength := 0;

end;

procedure TForm1.ResetDialog;
begin
  TaskDialog1.Caption := 'LCL-UI-Lab · 实验 24 TTaskDialog';
  TaskDialog1.Title := '';
  TaskDialog1.Text := '';
  TaskDialog1.ExpandedText := '';
  TaskDialog1.ExpandButtonCaption := '展开详细信息';
  TaskDialog1.CollapseButtonCaption := '收起详细信息';
  TaskDialog1.FooterText := '';
  TaskDialog1.FooterIcon := tdiNone;
  TaskDialog1.MainIcon := tdiInformation;
  TaskDialog1.CommonButtons := [tcbOk];
  TaskDialog1.DefaultButton := tcbOk;
  TaskDialog1.Buttons.Clear;
  TaskDialog1.RadioButtons.Clear;
  TaskDialog1.QueryChoices.Clear;
  TaskDialog1.VerificationText := '';
  TaskDialog1.SimpleQuery := '';
  TaskDialog1.QueryResult := '';
  TaskDialog1.Width := 620;
  TaskDialog1.Flags := [tfAllowDialogCancellation];
  TaskDialog1.ModalResult := mrNone;
  TaskDialog1.OnButtonClicked := @TaskDialogButtonClicked;
  TaskDialog1.OnRadioButtonClicked := nil;
  TaskDialog1.OnTimer := nil;
  FProgress := 0;
end;

procedure TForm1.TaskDialogButtonClicked(Sender: TObject; AModalResult: TModalResult; var ACanClose: Boolean);
begin
  Log('  OnButtonClicked: ModalResult=' + IntToStr(Ord(AModalResult)) + '，允许关闭=' + BoolToStr(ACanClose, True));
end;

procedure TForm1.TaskDialogRadioClicked(Sender: TObject);
begin
  Log('  OnRadioButtonClicked: 当前选中=' + TaskDialog1.RadioButton.Caption);
end;

procedure TForm1.TaskDialogTimer(Sender: TObject; TickCount: Cardinal; var Reset: Boolean);
begin
  if FProgress < 100 then
  begin
    Inc(FProgress, 2);
    if FProgress > 100 then FProgress := 100;
    TaskDialog1.ProgressBar.Position := FProgress;
    if FProgress >= 100 then
      TaskDialog1.ProgressBar.State := pbsNormal;
  end;
  Reset := False;
end;

procedure TForm1.ExecuteAndLog(const Scenario: string);
var
  R: Boolean;
begin
  Log('▶ 打开场景：' + Scenario);
  Log('  Title=' + TaskDialog1.Title + '｜Flags 已设置，等待用户选择');
  R := TaskDialog1.Execute(Handle);
  Log('◀ 关闭：Execute=' + BoolToStr(R, True) + '，ModalResult=' + IntToStr(Ord(TaskDialog1.ModalResult)) +
      '，验证复选框=' + BoolToStr(tfVerificationFlagChecked in TaskDialog1.Flags, True));
  if TaskDialog1.RadioButton <> nil then
    Log('  最后选中单选=' + TaskDialog1.RadioButton.Caption);
  if TaskDialog1.QueryResult <> '' then
    Log('  查询输入返回=' + TaskDialog1.QueryResult);
  StatusBar1.Panels[0].Text := '最近场景：' + Scenario;
  StatusBar1.Panels[1].Text := 'ModalResult=' + IntToStr(Ord(TaskDialog1.ModalResult));
end;

procedure TForm1.BtnInfoClick(Sender: TObject);
begin
  ResetDialog;
  TaskDialog1.Title := '更新已准备就绪';
  TaskDialog1.Text := 'LCL-UI-Lab v1.4.0 的离线包与站点截图已打包完成。' + LineEnding +
    '是否立即执行发布流程？';
  TaskDialog1.ExpandedText := '发布步骤：' + LineEnding +
    '1. 推送 GitHub 与 Gitee 的 main 分支和版本标签；' + LineEnding +
    '2. 上传 Windows x64 成品包到两端的 Release；' + LineEnding +
    '3. 向 zpascal.net 推送 bundle、截图与更新动态。';
  TaskDialog1.FooterText := 'LCL-UI-Lab · TTaskDialog 实验 24';
  TaskDialog1.FooterIcon := tdiInformation;
  TaskDialog1.MainIcon := tdiInformation;
  TaskDialog1.CommonButtons := [tcbOk, tcbCancel];
  TaskDialog1.DefaultButton := tcbOk;
  TaskDialog1.Width := 640;
  TaskDialog1.Flags := [tfAllowDialogCancellation, tfExpandedByDefault, tfExpandFooterArea];
  ExecuteAndLog('1 信息确认 + 展开详情');
end;

procedure TForm1.BtnWarnClick(Sender: TObject);
begin
  ResetDialog;
  TaskDialog1.Title := '校验发现 2 项风险';
  TaskDialog1.Text := '• 仓库工作区存在 1 个未跟踪文件' + LineEnding +
    '• Release 附件尚未完成摘要校验';
  TaskDialog1.FooterText := '继续前建议先完成备份与校验';
  TaskDialog1.FooterIcon := tdiWarning;
  TaskDialog1.MainIcon := tdiWarning;
  TaskDialog1.CommonButtons := [tcbYes, tcbNo, tcbCancel];
  TaskDialog1.DefaultButton := tcbNo;
  TaskDialog1.VerificationText := '我已备份配置与数据库，并知晓风险';
  TaskDialog1.Flags := [tfAllowDialogCancellation];
  TaskDialog1.Width := 640;
  ExecuteAndLog('2 警告 + 验证复选框');
end;

procedure TForm1.BtnCommandClick(Sender: TObject);
var
  B: TTaskDialogBaseButtonItem;
begin
  ResetDialog;
  TaskDialog1.Title := '选择发布方式';
  TaskDialog1.Text := '命令链接按钮（Command Links）适合承载带说明的下一步动作。';
  TaskDialog1.MainIcon := tdiNone;
  TaskDialog1.CommonButtons := [];
  TaskDialog1.Flags := [tfAllowDialogCancellation, tfUseCommandLinks];
  TaskDialog1.Width := 640;
  B := TaskDialog1.Buttons.Add;
  B.Caption := '立即发布到全部渠道';
  B.CommandLinkHint := 'GitHub + Gitee + zpascal.net 一次性完成同步';
  B.ModalResult := mrYes;
  B := TaskDialog1.Buttons.Add;
  B.Caption := '仅保存为草稿';
  B.CommandLinkHint := '保留当前改动，稍后手动核查后再发布';
  B.ModalResult := mrNo;
  B := TaskDialog1.Buttons.Add;
  B.Caption := '取消本次操作';
  B.CommandLinkHint := '不保存任何变更';
  B.ModalResult := mrCancel;
  TaskDialog1.Button := TTaskDialogButtonItem(TaskDialog1.Buttons[0]);
  ExecuteAndLog('3 自定义命令链接');
end;

procedure TForm1.BtnRadioClick(Sender: TObject);
var
  B: TTaskDialogBaseButtonItem;
begin
  ResetDialog;
  TaskDialog1.Title := '选择默认发布渠道';
  TaskDialog1.Text := '单选任务（Radio Buttons）配合验证复选框，适合需要先确认偏好的操作。';
  TaskDialog1.MainIcon := tdiQuestion;
  TaskDialog1.CommonButtons := [tcbOk, tcbCancel];
  TaskDialog1.DefaultButton := tcbOk;
  TaskDialog1.VerificationText := '发布完成后同时推送到 zpascal.net 项目页';
  TaskDialog1.Flags := [tfAllowDialogCancellation, tfVerificationFlagChecked];
  TaskDialog1.Width := 640;
  B := TaskDialog1.RadioButtons.Add;
  B.Caption := 'GitHub Releases（推荐）';
  B.ModalResult := 100;
  B := TaskDialog1.RadioButtons.Add;
  B.Caption := 'Gitee Releases';
  B.ModalResult := 101;
  B := TaskDialog1.RadioButtons.Add;
  B.Caption := '仅内部归档';
  B.ModalResult := 102;
  TaskDialog1.RadioButtons[0].Default := True;
  TaskDialog1.OnRadioButtonClicked := @TaskDialogRadioClicked;
  ExecuteAndLog('4 单选任务 + 复选框');
end;

procedure TForm1.BtnProgressClick(Sender: TObject);
begin
  ResetDialog;
  TaskDialog1.Title := '正在同步仓库与站点';
  TaskDialog1.Text := '进度由 OnTimer 回调驱动（tfCallbackTimer），每 80ms 前进 2%。';
  TaskDialog1.FooterText := '请不要关闭窗口，同步完成后自动结束';
  TaskDialog1.FooterIcon := tdiInformation;
  TaskDialog1.MainIcon := tdiInformation;
  TaskDialog1.CommonButtons := [tcbCancel];
  TaskDialog1.Flags := [tfAllowDialogCancellation, tfShowProgressBar, tfCallbackTimer];
  TaskDialog1.ProgressBar.Min := 0;
  TaskDialog1.ProgressBar.Max := 100;
  TaskDialog1.ProgressBar.Position := 0;
  TaskDialog1.ProgressBar.State := pbsNormal;
  TaskDialog1.OnTimer := @TaskDialogTimer;
  TaskDialog1.Width := 620;
  Log('▶ 打开场景：5 进度条任务（回调定时）');
  StatusBar1.Panels[0].Text := '最近场景：5 进度条任务';
  TaskDialog1.Execute(Handle);
  Log('◀ 进度任务关闭：ModalResult=' + IntToStr(Ord(TaskDialog1.ModalResult)) + '，Position=' + IntToStr(FProgress) + '%');
end;

procedure TForm1.BtnQueryClick(Sender: TObject);
begin
  ResetDialog;
  TaskDialog1.Title := '确认发布备注';
  TaskDialog1.Text := '输入本次更新的摘要，它将写入站点 update 动态与本地 WorkLog。';
  TaskDialog1.MainIcon := tdiInformation;
  TaskDialog1.CommonButtons := [tcbOk, tcbCancel];
  TaskDialog1.DefaultButton := tcbOk;
  TaskDialog1.SimpleQuery := 'LCL-UI-Lab v1.4.0：实验 24 TTaskDialog';
  TaskDialog1.SimpleQueryPasswordChar := #0;
  TaskDialog1.Flags := [tfAllowDialogCancellation, tfSimpleQuery, tfQueryFocused];
  TaskDialog1.Width := 640;
  ExecuteAndLog('6 查询输入（自定义按钮）');
end;

procedure TForm1.StartAutoState(AState: Integer);
begin
  case AState of
    1: BtnInfoClick(nil);
    2: BtnWarnClick(nil);
    3: BtnCommandClick(nil);
    4: BtnRadioClick(nil);
    5: BtnProgressClick(nil);
    6: BtnQueryClick(nil);
  end;
end;

procedure TForm1.TimerAutoTimer(Sender: TObject);
begin
  TimerAuto.Enabled := False;
  if FRunningAuto then Exit;
  FRunningAuto := True;
  try
    StartAutoState(FAutoState);
  finally
    FRunningAuto := False;
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
var
  P: Integer;
  V: string;
begin
  MemoLog.Clear;
  Log('LCL-UI-Lab 实验 24：TTaskDialog（Lazarus 4.8 / FPC 3.2.2 / Win64）');
  Log('TTaskDialog 位于 Dialogs 单元；原 LCLTaskDialog 单元自 3.99 起标记 deprecated。');
  Log('任务对话框支持 MainIcon / CommonButtons / Buttons / RadioButtons / VerificationText / ProgressBar / SimpleQuery。');
  Log('命令链接需 Flags 含 tfUseCommandLinks；进度回调需 tfCallbackTimer + OnTimer。');
  StatusBar1.Panels[0].Text := '就绪：请选择左侧场景';
  StatusBar1.Panels[2].Text := '24';
  FAutoState := 0;
  FRunningAuto := False;
  P := ParamCount;
  if P > 0 then
  begin
    V := ParamStr(1);
    if Copy(V, 1, 8) = '--state=' then
      FAutoState := StrToIntDef(Copy(V, 9, MaxInt), 0)
    else if (V = '--state') and (P >= 2) then
      FAutoState := StrToIntDef(ParamStr(2), 0);
  end;
  if FAutoState in [1..6] then
  begin
    TimerAuto.Interval := 600;
    TimerAuto.Enabled := True;
  end;
end;

end.




