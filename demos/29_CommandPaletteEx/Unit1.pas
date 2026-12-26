unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, ComCtrls,
  StdCtrls, LCLType, Types, Math;

type
  TCommandDef = class
  public
    Id: string;
    Title: string;
    Category: string;
    Shortcut: string;
    Hint: string;
    Keywords: string;
  end;

  TSearchHit = class
  public
    Cmd: TCommandDef;
    Score: Integer;
    Order: Integer;
  end;

  TForm1 = class(TForm)
    PanelHeader: TPanel;
    LabelBrand: TLabel;
    LabelBrandSub: TLabel;
    PanelHotkey: TPanel;
    PanelToolbar: TPanel;
    BtnOpenPalette: TButton;
    BtnToastDemo: TButton;
    LabelFilter: TLabel;
    ComboBoxCategory: TComboBox;
    BtnReset: TButton;
    LabelToolbarHint: TLabel;
    PanelBody: TPanel;
    PanelLeft: TPanel;
    PanelStats: TPanel;
    LabelStatsTitle: TLabel;
    LabelStatRunCap: TLabel;
    LabelStatRunVal: TLabel;
    LabelStatCmdCap: TLabel;
    LabelStatCmdVal: TLabel;
    LabelStatRecentCap: TLabel;
    LabelStatRecentVal: TLabel;
    LabelStatsFoot: TLabel;
    LabelRecentTitle: TLabel;
    ListViewRecent: TListView;
    LabelQuickTitle: TLabel;
    BtnQuickRun: TButton;
    BtnQuickBuild: TButton;
    BtnQuickPublish: TButton;
    LabelLeftFoot: TLabel;
    PanelCenter: TPanel;
    LabelSheetTitle: TLabel;
    LabelSheetSub: TLabel;
    ListViewCheat: TListView;
    StatusBar1: TStatusBar;
    PanelToast: TPanel;
    PanelToastBar: TPanel;
    LabelToastTitle: TLabel;
    LabelToastMsg: TLabel;
    ProgressBarToast: TProgressBar;
    PanelPalette: TPanel;
    PanelPaletteHeader: TPanel;
    LabelPaletteTitle: TLabel;
    LabelPaletteKeys: TLabel;
    EditPaletteSearch: TEdit;
    LabelPaletteCount: TLabel;
    ListBoxPalette: TListBox;
    LabelPaletteFooter: TLabel;
    Timer1: TTimer;
    TimerToast: TTimer;

    procedure FormCreate(Sender: TObject);
        procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Timer1Timer(Sender: TObject);
    procedure TimerToastTimer(Sender: TObject);
    procedure BtnOpenPaletteClick(Sender: TObject);
    procedure BtnToastDemoClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
    procedure BtnQuickRunClick(Sender: TObject);
    procedure BtnQuickBuildClick(Sender: TObject);
    procedure BtnQuickPublishClick(Sender: TObject);
    procedure ComboBoxCategoryChange(Sender: TObject);
    procedure ListViewCheatSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure ListViewCheatDblClick(Sender: TObject);
    procedure ListViewRecentDblClick(Sender: TObject);
    procedure EditPaletteSearchChange(Sender: TObject);
    procedure EditPaletteSearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ListBoxPaletteDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure ListBoxPaletteDblClick(Sender: TObject);
  private
    FCommands: TList;
    FResults: TList;
    FRecentIds: TStringList;
    FRecentTimes: TStringList;
    FToastQueue: TStringList;
    FLoaded: Boolean;
    FLoading: Boolean;
    FPaletteOpen: Boolean;
    FState: Integer;
    FExecCount: Integer;
    procedure AddCmd(const AId, ATitle, ACategory, AShortcut, AHint, AKeywords: string);
    procedure BuildCommands;
    procedure SeedRecent;
    procedure UpdateRecentList;
    procedure UpdateStats;
    function FindCommandById(const AId: string): TCommandDef;
    procedure RefreshCheatList;
    procedure SetCategoryFilter(const ACategory: string);
    procedure SelectCheatByTitle(const ATitle: string);
    procedure RefreshPaletteResults;
    procedure ShowPalette(const AQuery: string = '');
    procedure HidePalette;
    procedure ExecuteCommand(ACmd: TCommandDef);
    procedure ExecuteById(const AId: string);
    procedure QueueToast(const ATitle, AMsg: string; AAccent: TColor; AAutoHide: Boolean);
    procedure ShowNextToast;
    procedure PositionToast;
    procedure ApplyDemoState;
    procedure ResetWorkspace;
  end;

var
  Form1: TForm1;

{$R *.lfm}

implementation


function ParseStateParam: Integer;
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

function CategoryColor(const ACategory: string): TColor;
begin
  if ACategory = '文件与工作区' then
    Result := RGBToColor(37, 99, 235)
  else if ACategory = '编辑' then
    Result := RGBToColor(124, 58, 237)
  else if ACategory = '视图' then
    Result := RGBToColor(13, 148, 136)
  else if ACategory = '运行' then
    Result := RGBToColor(22, 163, 74)
  else if ACategory = '部署' then
    Result := RGBToColor(234, 88, 12)
  else
    Result := RGBToColor(100, 116, 139);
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

function SubseqMatch(const Needle, Haystack: string): Boolean;
var
  i, j: Integer;
begin
  Result := False;
  if (Needle = '') or (Haystack = '') then
    Exit;
  j := 1;
  for i := 1 to Length(Haystack) do
  begin
    if Haystack[i] = Needle[j] then
      Inc(j);
    if j > Length(Needle) then
      Exit(True);
  end;
end;

function CompareHits(Item1, Item2: Pointer): Integer;
var
  A, B: TSearchHit;
begin
  A := TSearchHit(Item1);
  B := TSearchHit(Item2);
  if A.Score <> B.Score then
    Result := B.Score - A.Score
  else
    Result := A.Order - B.Order;
end;

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  FCommands := TList.Create;
  FResults := TList.Create;
  FRecentIds := TStringList.Create;
  FRecentTimes := TStringList.Create;
  FToastQueue := TStringList.Create;
  FState := ParseStateParam;
  FExecCount := 12;
  FLoading := True;
  BuildCommands;
  SeedRecent;
  FLoading := False;
end;

procedure TForm1.FormDestroy(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to FResults.Count - 1 do
    TObject(FResults[i]).Free;
  FResults.Free;
  for i := 0 to FCommands.Count - 1 do
    TObject(FCommands[i]).Free;
  FCommands.Free;
  FRecentIds.Free;
  FRecentTimes.Free;
  FToastQueue.Free;
end;

procedure TForm1.AddCmd(const AId, ATitle, ACategory, AShortcut, AHint, AKeywords: string);
var
  C: TCommandDef;
begin
  C := TCommandDef.Create;
  C.Id := AId;
  C.Title := ATitle;
  C.Category := ACategory;
  C.Shortcut := AShortcut;
  C.Hint := AHint;
  C.Keywords := LowerCase(AKeywords + ' ' + AId + ' ' + ATitle);
  FCommands.Add(C);
end;

procedure TForm1.BuildCommands;
begin
  { 文件与工作区 }
  AddCmd('new', '新建工作流', '文件与工作区', 'Ctrl+N', '创建空白流程并打开节点画布', 'new create blank 新建');
  AddCmd('open', '打开工作流', '文件与工作区', 'Ctrl+O', '从本地文件打开已有流程', 'open load file 打开');
  AddCmd('save', '保存当前工作流', '文件与工作区', 'Ctrl+S', '覆盖保存当前编辑内容', 'save write 保存');
  AddCmd('import', '导入流程模板', '文件与工作区', 'Ctrl+Shift+I', '从模板库导入一套可运行流程', 'import template 模板');
  AddCmd('export', '导出为 JSON', '文件与工作区', 'Ctrl+E', '将流程导出为可移植 JSON 文件', 'export json 导出');
  { 编辑 }
  AddCmd('undo', '撤销上一步', '编辑', 'Ctrl+Z', '撤销最近的编辑操作', 'undo back 撤销');
  AddCmd('redo', '重做', '编辑', 'Ctrl+Y', '恢复刚刚撤销的编辑', 'redo forward 重做');
  AddCmd('find', '查找节点', '编辑', 'Ctrl+F', '在节点画布中按标题搜索节点', 'find search 查找');
  AddCmd('replace', '替换节点标题', '编辑', 'Ctrl+H', '批量替换节点标题文本', 'replace 替换');
  AddCmd('rename', '重命名当前节点', '编辑', 'F2', '修改选中节点的显示名称', 'rename 重命名');
  AddCmd('duplicate', '复制选中节点', '编辑', 'Ctrl+D', '复制节点及其参数配置', 'duplicate clone copy 复制');
  { 视图 }
  AddCmd('palette', '打开命令面板', '视图', 'Ctrl+K', '搜索并执行任意命令', 'palette command 命令面板 ctrl k');
  AddCmd('sidebar', '切换侧栏', '视图', 'Ctrl+B', '显示或隐藏左侧工具面板', 'sidebar panel 侧栏');
  AddCmd('logs', '切换日志面板', '视图', 'Ctrl+J', '显示或隐藏底部运行日志', 'logs console 日志');
  AddCmd('zoomin', '放大画布', '视图', 'Ctrl+=', '将节点画布放大一级', 'zoom in 放大');
  AddCmd('zoomout', '缩小画布', '视图', 'Ctrl+-', '将节点画布缩小一级', 'zoom out 缩小');
  AddCmd('fit', '适应窗口', '视图', 'Ctrl+0', '缩放并居中显示全部节点', 'fit center 适应');
  AddCmd('focus', '切换专注模式', '视图', 'F11', '隐藏侧栏，只保留命令速查区', 'focus zen 专注');
  { 运行 }
  AddCmd('run', '运行工作流', '运行', 'F5', '按拓扑顺序执行全部节点', 'run start execute 运行');
  AddCmd('pause', '暂停运行', '运行', 'F6', '暂停当前工作流运行并保留进度', 'pause hold 暂停');
  AddCmd('stop', '停止运行', '运行', 'Shift+F5', '终止当前运行并重置活动节点', 'stop abort 停止');
  AddCmd('step', '单步执行', '运行', 'F10', '只执行下一个待运行节点', 'step single 单步');
  AddCmd('rerun', '重新运行', '运行', 'Ctrl+F5', '清空状态并从头重新执行', 'rerun restart 重新');
  { 部署 }
  AddCmd('build', '构建发布包', '部署', 'Ctrl+Shift+B', '生成 Windows x64 发布压缩包', 'build package release 构建 发布');
  AddCmd('github', '同步到 GitHub', '部署', 'Ctrl+Shift+G', '提交并推送当前项目到 GitHub', 'github sync git 同步 发布');
  AddCmd('gitee', '同步到 Gitee', '部署', 'Ctrl+Shift+E', '推送当前项目到 Gitee 镜像仓库', 'gitee sync mirror 同步 发布');
  AddCmd('publish', '发布到站点', '部署', 'Ctrl+Shift+P', '上传截图与更新到 zpascal.net 项目页', 'publish deploy site 发布 站点');
  { 帮助 }
  AddCmd('shortcuts', '查看快捷键', '帮助', 'Ctrl+/', '打开完整快捷键速查表', 'shortcut key 快捷键');
  AddCmd('about', '关于本工具', '帮助', 'F1', '查看版本、构建信息与 UI 说明', 'about version 关于');
end;

procedure TForm1.SeedRecent;
begin
  FRecentIds.Clear;
  FRecentTimes.Clear;
  FRecentIds.Add('publish');
  FRecentTimes.Add('2 分钟前');
  FRecentIds.Add('run');
  FRecentTimes.Add('8 分钟前');
  FRecentIds.Add('find');
  FRecentTimes.Add('15 分钟前');
  FRecentIds.Add('sidebar');
  FRecentTimes.Add('30 分钟前');
end;

function TForm1.FindCommandById(const AId: string): TCommandDef;
var
  i: Integer;
  C: TCommandDef;
begin
  Result := nil;
  for i := 0 to FCommands.Count - 1 do
  begin
    C := TCommandDef(FCommands[i]);
    if SameText(C.Id, AId) then
      Exit(C);
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  if FLoaded then
    Exit;
  FLoaded := True;

  PanelHeader.Color := RGBToColor(17, 24, 39);
  LabelBrand.Font.Color := clWhite;
  LabelBrandSub.Font.Color := RGBToColor(203, 213, 225);
  PanelHotkey.Color := RGBToColor(22, 163, 74);
  PanelHotkey.Font.Color := clWhite;
  PanelToolbar.Color := clWhite;
  PanelBody.Color := RGBToColor(243, 244, 246);
  PanelLeft.Color := clWhite;
  PanelCenter.Color := RGBToColor(243, 244, 246);
  PanelStats.Color := RGBToColor(238, 242, 255);
  LabelStatsTitle.Font.Color := RGBToColor(30, 58, 138);
  LabelStatRunCap.Font.Color := RGBToColor(71, 85, 105);
  LabelStatCmdCap.Font.Color := RGBToColor(71, 85, 105);
  LabelStatRecentCap.Font.Color := RGBToColor(71, 85, 105);
  LabelStatRunVal.Font.Color := RGBToColor(29, 78, 216);
  LabelStatCmdVal.Font.Color := RGBToColor(124, 58, 237);
  LabelStatRecentVal.Font.Color := RGBToColor(15, 118, 110);
  LabelStatsFoot.Font.Color := RGBToColor(100, 116, 139);

  PanelPaletteHeader.Color := RGBToColor(17, 24, 39);
  LabelPaletteTitle.Font.Color := clWhite;
  LabelPaletteKeys.Font.Color := RGBToColor(203, 213, 225);
  LabelPaletteFooter.Color := RGBToColor(248, 250, 252);
  LabelPaletteFooter.Font.Color := RGBToColor(100, 116, 139);
  LabelToastTitle.Font.Color := RGBToColor(15, 23, 42);
  LabelToastMsg.Font.Color := RGBToColor(100, 116, 139);
  LabelSheetTitle.Font.Color := RGBToColor(15, 23, 42);
  LabelSheetSub.Font.Color := RGBToColor(100, 116, 139);
  LabelRecentTitle.Font.Color := RGBToColor(15, 23, 42);
  LabelQuickTitle.Font.Color := RGBToColor(15, 23, 42);
  LabelLeftFoot.Font.Color := RGBToColor(100, 116, 139);
  LabelToolbarHint.Font.Color := RGBToColor(100, 116, 139);

  FLoading := True;
  ComboBoxCategory.Items.Clear;
  ComboBoxCategory.Items.Add('全部分类');
  ComboBoxCategory.Items.Add('文件与工作区');
  ComboBoxCategory.Items.Add('编辑');
  ComboBoxCategory.Items.Add('视图');
  ComboBoxCategory.Items.Add('运行');
  ComboBoxCategory.Items.Add('部署');
  ComboBoxCategory.Items.Add('帮助');
  ComboBoxCategory.ItemIndex := 0;
  FLoading := False;

  UpdateStats;
  UpdateRecentList;
  RefreshCheatList;
  StatusBar1.Panels[0].Text := '就绪 · 29 条命令已加载 · 双击速查表或按 Ctrl+K';
  StatusBar1.Panels[1].Text := '最近执行：发布到站点';
  StatusBar1.Panels[2].Text := '快捷键：Ctrl+K';

  Timer1.Enabled := True;
end;

procedure TForm1.FormResize(Sender: TObject);
begin
  if PanelToast <> nil then
  begin
    PositionToast;
    if (PanelPalette <> nil) and PanelPalette.Visible then
    begin
      PanelPalette.Left := (ClientWidth - PanelPalette.Width) div 2;
      PanelPalette.Top := PanelHeader.Height + PanelToolbar.Height + 18;
    end;
  end;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (ssCtrl in Shift) and (Key = VK_K) then
  begin
    if FPaletteOpen then
      HidePalette
    else
      ShowPalette('');
    Key := 0;
    Exit;
  end;
  if Key = VK_F11 then
  begin
    ExecuteById('focus');
    Key := 0;
    Exit;
  end;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Timer1.Enabled := False;
  ApplyDemoState;
end;

procedure TForm1.TimerToastTimer(Sender: TObject);
begin
  if ProgressBarToast.Position > 2 then
    ProgressBarToast.Position := ProgressBarToast.Position - 2
  else
  begin
    TimerToast.Enabled := False;
    PanelToast.Visible := False;
    if FToastQueue.Count > 0 then
      ShowNextToast;
  end;
end;

procedure TForm1.UpdateStats;
begin
  LabelStatRunVal.Caption := IntToStr(FExecCount);
  LabelStatCmdVal.Caption := IntToStr(FCommands.Count);
  LabelStatRecentVal.Caption := IntToStr(FRecentIds.Count);
end;

procedure TForm1.UpdateRecentList;
var
  i: Integer;
  C: TCommandDef;
  It: TListItem;
  Txt: string;
begin
  ListViewRecent.Items.Clear;
  for i := 0 to FRecentIds.Count - 1 do
  begin
    C := FindCommandById(FRecentIds[i]);
    if C = nil then
      Continue;
    It := ListViewRecent.Items.Add;
    It.Caption := C.Title;
    if i < FRecentTimes.Count then
      Txt := FRecentTimes[i]
    else
      Txt := '刚刚';
    It.SubItems.Add(Txt);
    It.Data := C;
  end;
  UpdateStats;
end;

procedure TForm1.RefreshCheatList;
var
  i, Shown: Integer;
  C: TCommandDef;
  Cat: string;
  It: TListItem;
begin
  if FLoading then
    Exit;
  Cat := '全部分类';
  if ComboBoxCategory.ItemIndex > 0 then
    Cat := ComboBoxCategory.Items[ComboBoxCategory.ItemIndex];
  ListViewCheat.Items.Clear;
  Shown := 0;
  for i := 0 to FCommands.Count - 1 do
  begin
    C := TCommandDef(FCommands[i]);
    if (Cat <> '全部分类') and (C.Category <> Cat) then
      Continue;
    It := ListViewCheat.Items.Add;
    It.Caption := C.Shortcut;
    It.SubItems.Add(C.Title);
    It.SubItems.Add(C.Category);
    It.SubItems.Add(C.Hint);
    It.Data := C;
    Inc(Shown);
  end;
  LabelSheetSub.Caption := Format('双击任意行立即执行 · 当前显示 %d / %d 条命令 · 支持分类筛选与命令面板模糊搜索',
    [Shown, FCommands.Count]);
end;

procedure TForm1.SetCategoryFilter(const ACategory: string);
var
  i: Integer;
  Cat: string;
begin
  Cat := ACategory;
  if Cat = '' then
    Cat := '全部分类';
  FLoading := True;
  for i := 0 to ComboBoxCategory.Items.Count - 1 do
    if ComboBoxCategory.Items[i] = Cat then
    begin
      ComboBoxCategory.ItemIndex := i;
      Break;
    end;
  FLoading := False;
  RefreshCheatList;
end;

procedure TForm1.SelectCheatByTitle(const ATitle: string);
var
  i: Integer;
  It: TListItem;
begin
  for i := 0 to ListViewCheat.Items.Count - 1 do
  begin
    It := ListViewCheat.Items[i];
    if (It.SubItems.Count > 0) and (It.SubItems[0] = ATitle) then
    begin
      ListViewCheat.Selected := It;
      It.MakeVisible(True);
      Exit;
    end;
  end;
end;

procedure TForm1.ComboBoxCategoryChange(Sender: TObject);
begin
  if FLoading then
    Exit;
  RefreshCheatList;
  StatusBar1.Panels[0].Text := '分类筛选：' + ComboBoxCategory.Items[ComboBoxCategory.ItemIndex];
end;

procedure TForm1.ListViewCheatSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
var
  C: TCommandDef;
begin
  if (not Selected) or (Item = nil) then
    Exit;
  C := TCommandDef(Item.Data);
  if C <> nil then
    StatusBar1.Panels[0].Text := Format('已选中：%s（%s） · %s', [C.Title, C.Shortcut, C.Hint]);
end;

procedure TForm1.ListViewCheatDblClick(Sender: TObject);
var
  C: TCommandDef;
begin
  if ListViewCheat.Selected = nil then
    Exit;
  C := TCommandDef(ListViewCheat.Selected.Data);
  if C <> nil then
    ExecuteCommand(C);
end;

procedure TForm1.ListViewRecentDblClick(Sender: TObject);
var
  C: TCommandDef;
begin
  if ListViewRecent.Selected = nil then
    Exit;
  C := TCommandDef(ListViewRecent.Selected.Data);
  if C <> nil then
    ExecuteCommand(C);
end;

procedure TForm1.BtnOpenPaletteClick(Sender: TObject);
begin
  if FPaletteOpen then
    HidePalette
  else
    ShowPalette('');
end;

procedure TForm1.BtnToastDemoClick(Sender: TObject);
begin
  QueueToast('通知 · 构建完成', 'Windows x64 发布包已生成，可继续上传站点', RGBToColor(22, 163, 74), True);
  QueueToast('通知 · 截图已上传', '6 张实跑截图已推送到项目图库', RGBToColor(37, 99, 235), True);
  QueueToast('通知 · 归档完成', 'G 盘镜像与 manifest 已更新', RGBToColor(124, 58, 237), True);
  StatusBar1.Panels[0].Text := '通知队列演示：已加入 3 条通知';
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  ResetWorkspace;
end;

procedure TForm1.BtnQuickRunClick(Sender: TObject);
begin
  ExecuteById('run');
end;

procedure TForm1.BtnQuickBuildClick(Sender: TObject);
begin
  ExecuteById('build');
end;

procedure TForm1.BtnQuickPublishClick(Sender: TObject);
begin
  ExecuteById('publish');
end;

procedure TForm1.ResetWorkspace;
begin
  FPaletteOpen := False;
  PanelPalette.Visible := False;
  TimerToast.Enabled := False;
  PanelToast.Visible := False;
  FToastQueue.Clear;
  FExecCount := 12;
  SeedRecent;
  SetCategoryFilter('全部分类');
  UpdateStats;
  UpdateRecentList;
  LabelStatsFoot.Caption := '最近一次：发布到站点 · 2 分钟前';
  StatusBar1.Panels[0].Text := '工作区已重置 · 29 条命令已加载';
  StatusBar1.Panels[1].Text := '最近执行：发布到站点';
end;

procedure TForm1.RefreshPaletteResults;
var
  i, j, Score, RecentPos: Integer;
  Q, Hay: string;
  C: TCommandDef;
  H: TSearchHit;
begin
  Q := LowerCase(Trim(EditPaletteSearch.Text));
  for i := 0 to FResults.Count - 1 do
    TObject(FResults[i]).Free;
  FResults.Clear;

  for i := 0 to FCommands.Count - 1 do
  begin
    C := TCommandDef(FCommands[i]);
    Score := 0;
    if Q = '' then
    begin
      Score := 1;
      RecentPos := FRecentIds.IndexOf(C.Id);
      if RecentPos >= 0 then
        Score := 1000 - RecentPos * 10;
      H := TSearchHit.Create;
      H.Cmd := C;
      H.Score := Score;
      H.Order := i;
      FResults.Add(H);
      Continue;
    end;

    Hay := LowerCase(C.Title);
    if Hay = Q then
      Score := Max(Score, 650)
    else if Copy(Hay, 1, Length(Q)) = Q then
      Score := Max(Score, 480)
    else if Pos(Q, Hay) > 0 then
      Score := Max(Score, 380);

    if Pos(Q, LowerCase(C.Category)) > 0 then
      Score := Max(Score, 260);
    if Pos(Q, LowerCase(C.Shortcut)) > 0 then
      Score := Max(Score, 300);
    if Pos(Q, LowerCase(C.Keywords)) > 0 then
      Score := Max(Score, 220);
    if Pos(Q, LowerCase(C.Hint)) > 0 then
      Score := Max(Score, 160);

    if Score = 0 then
    begin
      { 逐字符子序列匹配：如 “fb” 命中“发布到站点” }
      if SubseqMatch(Q, LowerCase(C.Title)) then
        Score := 90;
    end;

    if Score > 0 then
    begin
      H := TSearchHit.Create;
      H.Cmd := C;
      H.Score := Score;
      H.Order := i;
      FResults.Add(H);
    end;
  end;

  FResults.Sort(@CompareHits);
  ListBoxPalette.Items.BeginUpdate;
  try
    ListBoxPalette.Items.Clear;
    for j := 0 to FResults.Count - 1 do
    begin
      H := TSearchHit(FResults[j]);
      ListBoxPalette.Items.AddObject(H.Cmd.Title, H.Cmd);
    end;
  finally
    ListBoxPalette.Items.EndUpdate;
  end;

  if ListBoxPalette.Items.Count > 0 then
    ListBoxPalette.ItemIndex := 0
  else
    ListBoxPalette.ItemIndex := -1;

  if Q = '' then
    LabelPaletteCount.Caption := Format('共 %d 条命令 · 最近命令优先', [FResults.Count])
  else
    LabelPaletteCount.Caption := Format('找到 %d 条命令 · 关键词“%s”', [FResults.Count, Trim(EditPaletteSearch.Text)]);
end;

procedure TForm1.ShowPalette(const AQuery: string);
begin
  FPaletteOpen := True;
  PanelPalette.Left := (ClientWidth - PanelPalette.Width) div 2;
  PanelPalette.Top := PanelHeader.Height + PanelToolbar.Height + 18;
  PanelPalette.Visible := True;
  PanelPalette.BringToFront;
  FLoading := True;
  EditPaletteSearch.Text := AQuery;
  FLoading := False;
  RefreshPaletteResults;
  if ListBoxPalette.Items.Count > 0 then
    ListBoxPalette.ItemIndex := 0;
  EditPaletteSearch.SetFocus;
end;

procedure TForm1.HidePalette;
begin
  FPaletteOpen := False;
  PanelPalette.Visible := False;
  ListViewCheat.SetFocus;
end;

procedure TForm1.EditPaletteSearchChange(Sender: TObject);
begin
  if FLoading or (not FPaletteOpen) then
    Exit;
  RefreshPaletteResults;
end;

procedure TForm1.EditPaletteSearchKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  Idx: Integer;
begin
  if Key = VK_ESCAPE then
  begin
    HidePalette;
    Key := 0;
    Exit;
  end;
  if Key = VK_DOWN then
  begin
    if ListBoxPalette.Items.Count > 0 then
    begin
      Idx := ListBoxPalette.ItemIndex + 1;
      if Idx >= ListBoxPalette.Items.Count then
        Idx := 0;
      ListBoxPalette.ItemIndex := Idx;
    end;
    Key := 0;
    Exit;
  end;
  if Key = VK_UP then
  begin
    if ListBoxPalette.Items.Count > 0 then
    begin
      Idx := ListBoxPalette.ItemIndex - 1;
      if Idx < 0 then
        Idx := ListBoxPalette.Items.Count - 1;
      ListBoxPalette.ItemIndex := Idx;
    end;
    Key := 0;
    Exit;
  end;
  if Key = VK_RETURN then
  begin
    if (ListBoxPalette.ItemIndex >= 0) and
       (ListBoxPalette.ItemIndex < ListBoxPalette.Items.Count) then
      ExecuteCommand(TCommandDef(ListBoxPalette.Items.Objects[ListBoxPalette.ItemIndex]));
    Key := 0;
    Exit;
  end;
end;

procedure TForm1.ListBoxPaletteDblClick(Sender: TObject);
begin
  if (ListBoxPalette.ItemIndex >= 0) and
     (ListBoxPalette.ItemIndex < ListBoxPalette.Items.Count) then
    ExecuteCommand(TCommandDef(ListBoxPalette.Items.Objects[ListBoxPalette.ItemIndex]));
end;

procedure TForm1.ListBoxPaletteDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  LB: TListBox;
  C: TCanvas;
  Cmd: TCommandDef;
  Accent, Bg: TColor;
  CatW, SW: Integer;
  BR: TRect;
begin
  LB := TListBox(Control);
  C := LB.Canvas;
  if (Index < 0) or (Index >= LB.Items.Count) then
    Exit;
  Cmd := TCommandDef(LB.Items.Objects[Index]);
  if Cmd = nil then
    Exit;
  Accent := CategoryColor(Cmd.Category);

  if odSelected in State then
    Bg := RGBToColor(238, 242, 255)
  else if Odd(Index) then
    Bg := RGBToColor(248, 250, 252)
  else
    Bg := clWhite;
  C.Brush.Style := bsSolid;
  C.Brush.Color := Bg;
  C.FillRect(Rect);

  { 左侧分类色条 }
  C.Brush.Color := Accent;
  BR := Rect;
  BR.Left := Rect.Left + 6;
  BR.Right := Rect.Left + 10;
  BR.Top := Rect.Top + 9;
  BR.Bottom := Rect.Bottom - 9;
  C.FillRect(BR);

  { 标题 }
  C.Brush.Style := bsClear;
  C.Font.Name := 'Microsoft YaHei';
  C.Font.Height := -18;
  C.Font.Style := [fsBold];
  if odSelected in State then
    C.Font.Color := RGBToColor(29, 78, 216)
  else
    C.Font.Color := RGBToColor(15, 23, 42);
  C.TextOut(Rect.Left + 20, Rect.Top + 4, FitText(C, Cmd.Title, LB.ClientWidth - 190));

  { 第二行：分类 + 说明 }
  C.Font.Height := -13;
  C.Font.Style := [];
  C.Font.Color := Accent;
  C.TextOut(Rect.Left + 20, Rect.Top + 26, Cmd.Category);
  CatW := C.TextWidth(Cmd.Category);
  C.Font.Color := RGBToColor(100, 116, 139);
  C.TextOut(Rect.Left + 20 + CatW + 10, Rect.Top + 26,
    FitText(C, '· ' + Cmd.Hint, LB.ClientWidth - 230 - CatW));

  { 右侧快捷键 }
  C.Font.Height := -14;
  C.Font.Style := [fsBold];
  C.Font.Color := RGBToColor(71, 85, 105);
  SW := C.TextWidth(Cmd.Shortcut);
  C.TextOut(Rect.Right - 16 - SW, Rect.Top + 15, Cmd.Shortcut);

  { 分隔线 }
  C.Pen.Style := psSolid;
  C.Pen.Color := RGBToColor(226, 232, 240);
  C.Line(Rect.Left + 12, Rect.Bottom - 1, Rect.Right - 12, Rect.Bottom - 1);
end;

procedure TForm1.ExecuteCommand(ACmd: TCommandDef);
var
  i: Integer;
begin
  if ACmd = nil then
    Exit;
  Inc(FExecCount);

  for i := FRecentIds.Count - 1 downto 0 do
    if SameText(FRecentIds[i], ACmd.Id) then
    begin
      FRecentIds.Delete(i);
      if i < FRecentTimes.Count then
        FRecentTimes.Delete(i);
    end;
  FRecentIds.Insert(0, ACmd.Id);
  FRecentTimes.Insert(0, '刚刚');
  while FRecentIds.Count > 8 do
  begin
    FRecentIds.Delete(FRecentIds.Count - 1);
    if FRecentTimes.Count >= FRecentIds.Count + 1 then
      FRecentTimes.Delete(FRecentTimes.Count - 1);
  end;

  UpdateRecentList;
  LabelStatsFoot.Caption := '最近一次：' + ACmd.Title + ' · 刚刚';
  StatusBar1.Panels[1].Text := '最近执行：' + ACmd.Title;

  if FPaletteOpen then
    HidePalette;

  if ACmd.Id = 'focus' then
  begin
    PanelLeft.Visible := not PanelLeft.Visible;
    if PanelLeft.Visible then
      StatusBar1.Panels[0].Text := '已退出专注模式 · 左侧面板已恢复'
    else
      StatusBar1.Panels[0].Text := '已进入专注模式 · 再次按 F11 恢复左侧面板';
    QueueToast('已执行 · 切换专注模式', StatusBar1.Panels[0].Text, CategoryColor(ACmd.Category), True);
  end
  else if ACmd.Id = 'shortcuts' then
    QueueToast('已执行 · 查看快捷键', 'Ctrl+K 命令面板 · F5 运行 · F6 暂停 · F11 专注模式', CategoryColor(ACmd.Category), True)
  else if ACmd.Id = 'about' then
    QueueToast('已执行 · 关于本工具', 'LCL 高级控件实验 29 · 命令面板与通知中心 v1.0', CategoryColor(ACmd.Category), True)
  else if ACmd.Id = 'pause' then
    QueueToast('已执行 · 暂停运行', '已暂停当前工作流，并保留所有已完成步骤的状态', CategoryColor(ACmd.Category), True)
  else
    QueueToast('已执行 · ' + ACmd.Title, ACmd.Hint, CategoryColor(ACmd.Category), True);
end;

procedure TForm1.ExecuteById(const AId: string);
begin
  ExecuteCommand(FindCommandById(AId));
end;

procedure TForm1.PositionToast;
begin
  PanelToast.Left := ClientWidth - PanelToast.Width - 20;
  PanelToast.Top := PanelHeader.Height + PanelToolbar.Height + 14;
end;

procedure TForm1.QueueToast(const ATitle, AMsg: string; AAccent: TColor;
  AAutoHide: Boolean);
var
  Flag: string;
begin
  if AAutoHide then
    Flag := '1'
  else
    Flag := '0';
  FToastQueue.Add(ATitle + #1 + AMsg + #1 + IntToStr(AAccent) + #1 + Flag);
  if not PanelToast.Visible then
    ShowNextToast;
end;

procedure TForm1.ShowNextToast;
var
  S: string;
  Parts: TStringArray;
  Accent: TColor;
  AutoHide: Boolean;
begin
  if FToastQueue.Count = 0 then
  begin
    TimerToast.Enabled := False;
    PanelToast.Visible := False;
    Exit;
  end;
  S := FToastQueue[0];
  FToastQueue.Delete(0);
  Parts := S.Split([#1]);
  if Length(Parts) < 4 then
    Exit;
  LabelToastTitle.Caption := Parts[0];
  LabelToastMsg.Caption := Parts[1];
  Accent := StrToIntDef(Parts[2], clBlue);
  AutoHide := Parts[3] = '1';
  PanelToastBar.Color := Accent;
  PositionToast;
  ProgressBarToast.Position := 100;
  PanelToast.Visible := True;
  PanelToast.BringToFront;
  TimerToast.Enabled := AutoHide;
end;

procedure TForm1.ApplyDemoState;
begin
  case FState of
    1:
      begin
        SetCategoryFilter('全部分类');
        SelectCheatByTitle('发布到站点');
        StatusBar1.Panels[0].Text := '就绪 · 29 条命令已加载 · 双击速查表或按 Ctrl+K';
      end;
    2:
      begin
        ShowPalette('');
        if ListBoxPalette.Items.Count > 0 then
          ListBoxPalette.ItemIndex := 0;
        ListBoxPalette.SetFocus;
      end;
    3:
      begin
        ShowPalette('发布');
      end;
    4:
      begin
        ShowPalette('运行');
        if ListBoxPalette.Items.Count > 1 then
          ListBoxPalette.ItemIndex := 1;
      end;
    5:
      begin
        SetCategoryFilter('全部分类');
        ExecuteById('publish');
        TimerToast.Enabled := False;
        ProgressBarToast.Position := 68;
        PanelToast.Visible := True;
        PanelToast.BringToFront;
      end;
    6:
      begin
        SetCategoryFilter('运行');
        ExecuteById('pause');
        QueueToast('通知 · 调度器同步', '工作流调度状态已同步到后台服务', RGBToColor(37, 99, 235), True);
        QueueToast('通知 · 自动保存完成', '当前流程已自动保存到工作区', RGBToColor(124, 58, 237), True);
        TimerToast.Enabled := False;
        ProgressBarToast.Position := 76;
        LabelToastTitle.Caption := '已执行 · 暂停运行';
        LabelToastMsg.Caption := '已暂停当前工作流 · 通知队列中还有 2 条等待展示';
        PanelToast.Visible := True;
        PanelToast.BringToFront;
        StatusBar1.Panels[0].Text := '分类筛选：运行 · 已显示 5 / 29 条命令';
      end;
  end;
end;

end.