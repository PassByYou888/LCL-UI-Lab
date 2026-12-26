unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Menus, ActnList, LCLType;

type
  TForm1 = class(TForm)
    ActionList1: TActionList;
    ActNew: TAction;
    ActOpen: TAction;
    ActSave: TAction;
    ActShowLog: TAction;
    ActWordWrap: TAction;
    ActAbout: TAction;
    MainMenu1: TMainMenu;
    MenuFile: TMenuItem;
    MenuNew: TMenuItem;
    MenuOpen: TMenuItem;
    MenuSave: TMenuItem;
    MenuSep1: TMenuItem;
    MenuExit: TMenuItem;
    MenuView: TMenuItem;
    MenuShowLog: TMenuItem;
    MenuWordWrap: TMenuItem;
    MenuHelp: TMenuItem;
    MenuAbout: TMenuItem;
    PopupMenu1: TPopupMenu;
    PopNew: TMenuItem;
    PopSave: TMenuItem;
    PopSep1: TMenuItem;
    PopWordWrap: TMenuItem;
    LabelDoc: TLabel;
    LabelLog: TLabel;
    MemoDoc: TMemo;
    MemoLog: TMemo;
    BtnNew: TButton;
    BtnToggleLog: TButton;
    LabelHint: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ActNewExecute(Sender: TObject);
    procedure ActOpenExecute(Sender: TObject);
    procedure ActSaveExecute(Sender: TObject);
    procedure ActShowLogExecute(Sender: TObject);
    procedure ActWordWrapExecute(Sender: TObject);
    procedure ActAboutExecute(Sender: TObject);
    procedure MenuExitClick(Sender: TObject);
    procedure MemoDocChange(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FCurrentFile: string;
    FDocModified: Boolean;
    FOpenDialog: TOpenDialog;
    FSaveDialog: TSaveDialog;
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
    procedure UpdateTitle;
    procedure LogAction(const AMsg: string);
    procedure ApplyState(AState: Integer);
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

procedure TForm1.UpdateTitle;
var
  FilePart, ModPart: string;
begin
  if FCurrentFile = '' then FilePart := '未命名' else FilePart := ExtractFileName(FCurrentFile);
  if FDocModified then ModPart := ' *' else ModPart := '';
  Caption := 'LCL 控件普查实验 10 - 主菜单 / 右键菜单 / TActionList [' + FilePart + ModPart + ']';
end;

procedure TForm1.LogAction(const AMsg: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AMsg);
  MemoLog.SelStart := Length(MemoLog.Lines.Text);
  SetStatus(AMsg);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FCurrentFile := '';
  FDocModified := False;

  FOpenDialog := TOpenDialog.Create(Self);
  FOpenDialog.Title := '打开文本文件';
  FOpenDialog.Filter := '文本文件 (*.txt)|*.txt|所有文件 (*.*)|*.*';
  FOpenDialog.DefaultExt := 'txt';

  FSaveDialog := TSaveDialog.Create(Self);
  FSaveDialog.Title := '保存文本文件';
  FSaveDialog.Filter := '文本文件 (*.txt)|*.txt|所有文件 (*.*)|*.*';
  FSaveDialog.DefaultExt := 'txt';
  FSaveDialog.Options := FSaveDialog.Options + [ofOverwritePrompt];

  MemoLog.Lines.Clear;
  MemoLog.Lines.Add('10_MenuActionsEx 启动');
  MemoLog.Lines.Add('Action 数量：' + IntToStr(ActionList1.ActionCount));
  MemoLog.Lines.Add('TOpenDialog.Filter=' + FOpenDialog.Filter);
  MemoLog.Lines.Add('TSaveDialog.Title=' + FSaveDialog.Title);
  MemoLog.Lines.Add('主菜单共 3 项，PopupMenu1 绑定 MemoDoc.PopupMenu');
  MemoLog.Lines.Add('等待用户点击菜单或按钮...');

  ActShowLog.Checked := True;
  ActWordWrap.Checked := False;
  UpdateTitle;
  FReady := True;
  StatusBar1.Panels[0].Text := '当前文件：未命名';
  SetStatus('状态 1：菜单/动作就绪，日志面板显示中');
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  if AState = 2 then
  begin
    ActNew.Execute;
    MemoDoc.Lines.Add('这是通过 --state=2 触发 ActNew.Execute 后写入的内容。');
    MemoDoc.Lines.Add('第二行：验证 TAction.OnExecute 与菜单/按钮共享动作。');
    FDocModified := True;
    UpdateTitle;
    ActWordWrap.Execute;
    LogAction('状态 2：ActNew.Execute + ActWordWrap.Execute 已执行');
  end
  else if AState = 3 then
  begin
    ActShowLog.Execute;
    ActAbout.Execute;
    MemoDoc.Lines.Add('状态 3：日志面板通过 ActShowLog.Execute 切换隐藏。');
    MemoDoc.Lines.Add('Action 仍然存在于 ActionList1 中，主菜单与右键菜单同步。');
    FDocModified := True;
    UpdateTitle;
    LogAction('状态 3：ActShowLog.Execute + ActAbout.Execute 已执行');
  end
  else
  begin
    SetStatus('状态 1：菜单/动作就绪，日志面板显示中');
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.ActNewExecute(Sender: TObject);
begin
  MemoDoc.Lines.Clear;
  FCurrentFile := '';
  FDocModified := False;
  UpdateTitle;
  StatusBar1.Panels[0].Text := '当前文件：未命名';
  LogAction('Action=ActNew 执行：新建空白文档');
end;

procedure TForm1.ActOpenExecute(Sender: TObject);
begin
  if not FOpenDialog.Execute then
  begin
    LogAction('Action=ActOpen 取消：未选择文件');
    Exit;
  end;
  if FileExists(FOpenDialog.FileName) then
  begin
    FReady := False;
    try
      MemoDoc.Lines.LoadFromFile(FOpenDialog.FileName);
    finally
      FReady := True;
    end;
    FCurrentFile := FOpenDialog.FileName;
    FDocModified := False;
    UpdateTitle;
    StatusBar1.Panels[0].Text := '当前文件：' + FCurrentFile;
    LogAction('Action=ActOpen 执行：已打开 ' + ExtractFileName(FCurrentFile));
  end;
end;

procedure TForm1.ActSaveExecute(Sender: TObject);
begin
  if FCurrentFile = '' then
  begin
    if not FSaveDialog.Execute then
    begin
      LogAction('Action=ActSave 取消：未选择保存路径');
      Exit;
    end;
    FCurrentFile := FSaveDialog.FileName;
  end;
  MemoDoc.Lines.SaveToFile(FCurrentFile);
  FDocModified := False;
  UpdateTitle;
  StatusBar1.Panels[0].Text := '当前文件：' + FCurrentFile;
  LogAction('Action=ActSave 执行：已保存到 ' + ExtractFileName(FCurrentFile));
end;

procedure TForm1.ActShowLogExecute(Sender: TObject);
begin
  MemoLog.Visible := not MemoLog.Visible;
  ActShowLog.Checked := MemoLog.Visible;
  LabelLog.Visible := MemoLog.Visible;
  if FReady then
    LogAction('Action=ActShowLog 执行：日志面板可见=' + BoolToStr(MemoLog.Visible, True));
end;

procedure TForm1.ActWordWrapExecute(Sender: TObject);
begin
  MemoDoc.WordWrap := not MemoDoc.WordWrap;
  ActWordWrap.Checked := MemoDoc.WordWrap;
  if FReady then
    LogAction('Action=ActWordWrap 执行：WordWrap=' + BoolToStr(MemoDoc.WordWrap, True));
end;

procedure TForm1.ActAboutExecute(Sender: TObject);
begin
  LogAction('Action=ActAbout 执行：LCL 控件普查实验 10（菜单/动作/对话框绑定）');
end;

procedure TForm1.MenuExitClick(Sender: TObject);
begin
  LogAction('菜单 文件/退出 被点击（本实验默认禁用，演示句柄绑定）');
end;

procedure TForm1.MemoDocChange(Sender: TObject);
begin
  if not FReady then Exit;
  FDocModified := True;
  UpdateTitle;
  StatusBar1.Panels[0].Text := '编辑中：当前文件 ' + ExtractFileName(FCurrentFile);
end;

end.