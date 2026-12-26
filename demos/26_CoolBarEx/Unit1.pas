unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Spin, Math;

type
  TTaskRec = record
    Title: string;
    Kind: string;
    Size: string;
    State: string;
    Progress: string;
    Modified: string;
  end;

  TForm1 = class(TForm)
    CoolBar1: TCoolBar;
    ToolBarBrand: TToolBar;
    BtnNew: TToolButton;
    BtnStart: TToolButton;
    BtnPause: TToolButton;
    PanelSearch: TPanel;
    LabelSearch: TLabel;
    EditSearch: TEdit;
    ComboFilter: TComboBox;
    LabelCount: TLabel;
    ToolBarView: TToolBar;
    BtnRefresh: TToolButton;
    BtnResetFilter: TToolButton;
    StatusBar1: TStatusBar;
    PanelBody: TPanel;
    PanelLeft: TPanel;
    LabelPanelTitle: TLabel;
    LabelPanelSub: TLabel;
    BtnToggleSearch: TButton;
    BtnToggleText: TButton;
    BtnToggleTheme: TButton;
    LabelGrab: TLabel;
    ComboGrab: TComboBox;
    LabelWidth: TLabel;
    SpinWidth: TSpinEdit;
    ChkFixedOrder: TCheckBox;
    LabelLog: TLabel;
    LogMemo: TMemo;
    Splitter1: TSplitter;
    ListView1: TListView;
    ImageList1: TImageList;
    Timer1: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure CoolBar1Change(Sender: TObject);
    procedure BtnNewClick(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnPauseClick(Sender: TObject);
    procedure BtnRefreshClick(Sender: TObject);
    procedure BtnResetFilterClick(Sender: TObject);
    procedure BtnToggleSearchClick(Sender: TObject);
    procedure BtnToggleTextClick(Sender: TObject);
    procedure BtnToggleThemeClick(Sender: TObject);
    procedure ComboGrabChange(Sender: TObject);
    procedure SpinWidthChange(Sender: TObject);
    procedure ChkFixedOrderChange(Sender: TObject);
    procedure EditSearchChange(Sender: TObject);
    procedure ComboFilterChange(Sender: TObject);
    procedure ListView1SelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
  private
    FState: Integer;
    FReady: Boolean;
    procedure Log(const S: string);
    procedure RefreshList;
    procedure FixCoolBarMetrics;
    procedure ApplyDemoState;
    procedure AddIcon(AIndex: Integer; AColor: TColor; const AGlyph: string);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

const
  TASKS: array[0..6] of TTaskRec = (
    (Title: '项目演示录屏_4K.mp4'; Kind: '视频'; Size: '862 MB'; State: '已完成'; Progress: '100%'; Modified: '今天 09:12'),
    (Title: '客户现场备份.zip'; Kind: '归档'; Size: '1.2 GB'; State: '已完成'; Progress: '100%'; Modified: '昨天 22:40'),
    (Title: '年度报告终稿.pdf'; Kind: '文档'; Size: '18.4 MB'; State: '下载中'; Progress: '68%'; Modified: '今天 10:05'),
    (Title: '安装包_v5.2.exe'; Kind: '安装包'; Size: '245 MB'; State: '等待中'; Progress: '0%'; Modified: '今天 08:30'),
    (Title: '培训课程_02.mp4'; Kind: '视频'; Size: '1.5 GB'; State: '下载中'; Progress: '42%'; Modified: '今天 10:21'),
    (Title: '设计素材合集.zip'; Kind: '归档'; Size: '3.1 GB'; State: '已暂停'; Progress: '55%'; Modified: '昨天 18:02'),
    (Title: '接口说明文档.pdf'; Kind: '文档'; Size: '6.2 MB'; State: '已完成'; Progress: '100%'; Modified: '今天 07:45')
  );

function RGB(R, G, B: Byte): TColor;
begin
  Result := TColor(R or (G shl 8) or (B shl 16));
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

procedure TForm1.Log(const S: string);
begin
  LogMemo.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + S);
  LogMemo.SelStart := Length(LogMemo.Text);
  StatusBar1.Panels[1].Text := S;
end;

procedure TForm1.AddIcon(AIndex: Integer; AColor: TColor; const AGlyph: string);
var
  b: TBitmap;
begin
  b := TBitmap.Create;
  try
    b.SetSize(24, 24);
    b.Canvas.Brush.Color := AColor;
    b.Canvas.FillRect(0, 0, 24, 24);
    b.Canvas.Font.Name := 'Segoe UI Symbol';
    b.Canvas.Font.Height := -15;
    b.Canvas.Font.Color := clWhite;
    b.Canvas.Font.Style := [fsBold];
    b.Canvas.TextOut(3, 2, AGlyph);
    ImageList1.Add(b, nil);
  finally
    b.Free;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FState := SelectedState;
  FReady := False;

  AddIcon(0, RGB(37, 99, 235), '+');
  AddIcon(1, RGB(22, 163, 74), '>');
  AddIcon(2, RGB(217, 119, 6), 'II');
  AddIcon(3, RGB(71, 85, 105), '=');
  AddIcon(4, RGB(13, 148, 136), 'R');

  CoolBar1.GrabStyle := TGrabStyle(ComboGrab.ItemIndex);
  CoolBar1.GrabWidth := SpinWidth.Value;
  CoolBar1.ShowText := True;
  CoolBar1.Themed := True;

  RefreshList;
  FReady := True;
  StatusBar1.Panels[0].Text := 'TCoolBar 已就绪：3 个带 / 主题外观 / gsDouble 抓手';
  StatusBar1.Panels[2].Text := '实验 26 · LCL 4.8';
  Log('TCoolBar 已加载：3 个 Band，ShowText=True，Themed=True');
end;

procedure TForm1.RefreshList;
var
  i, idx: Integer;
  it: TListItem;
  q, kind: string;
begin
  q := LowerCase(Trim(EditSearch.Text));
  kind := '';
  if ComboFilter.ItemIndex > 0 then
    kind := ComboFilter.Items[ComboFilter.ItemIndex];

  ListView1.Items.BeginUpdate;
  try
    ListView1.Items.Clear;
    idx := 0;
    for i := 0 to High(TASKS) do
    begin
      if (kind <> '') and (TASKS[i].Kind <> kind) then
        Continue;
      if (q <> '') and (Pos(q, LowerCase(TASKS[i].Title)) = 0) and
         (Pos(q, LowerCase(TASKS[i].Kind)) = 0) then
        Continue;
      it := ListView1.Items.Add;
      it.Caption := TASKS[i].Title;
      it.SubItems.Add(TASKS[i].Kind);
      it.SubItems.Add(TASKS[i].Size);
      it.SubItems.Add(TASKS[i].State);
      it.SubItems.Add(TASKS[i].Progress);
      it.SubItems.Add(TASKS[i].Modified);
      Inc(idx);
    end;
    if idx = 0 then
    begin
      it := ListView1.Items.Add;
      it.Caption := '没有匹配的任务';
      it.SubItems.Add('-');
      it.SubItems.Add('-');
      it.SubItems.Add('-');
      it.SubItems.Add('-');
      it.SubItems.Add('-');
    end;
    LabelCount.Caption := Format('%d 项', [idx]);
  finally
    ListView1.Items.EndUpdate;
  end;
end;

procedure TForm1.FixCoolBarMetrics;
var
  i: Integer;
  s: string;
begin
  // LCL 4.8 TCoolBar 实证：DoFontChanged 在 Canvas 句柄分配前会直接返回，
  // 导致从 LFM 加载的 Band.Text 的 FTextWidth/FTextHeight 保持为 0，
  // 表现为带标题文字与带内控件重叠、文字贴底被裁剪。句柄就绪后强制重算。
  CoolBar1.Canvas.Handle;
  CoolBar1.Font.Height := CoolBar1.Font.Height - 1;
  CoolBar1.Font.Height := CoolBar1.Font.Height + 1;
  for i := 0 to CoolBar1.Bands.Count - 1 do
  begin
    s := CoolBar1.Bands[i].Text;
    if s <> '' then
    begin
      CoolBar1.Bands[i].Text := '';
      CoolBar1.Bands[i].Text := s;
    end;
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FixCoolBarMetrics;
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
    BtnToggleSearchClick(nil)
  else if FState = 3 then
    BtnToggleTextClick(nil)
  else if FState = 4 then
  begin
    ComboGrab.ItemIndex := 4;
    ComboGrabChange(nil);
    SpinWidth.Value := 14;
    SpinWidthChange(nil);
    BtnToggleThemeClick(nil);
  end
  else if FState = 5 then
  begin
    ComboFilter.ItemIndex := 1;
    ComboFilterChange(nil);
  end;
end;

procedure TForm1.CoolBar1Change(Sender: TObject);
begin
  if FReady then
    Log('布局变化：CoolBar 带的顺序 / 尺寸已更新');
end;

procedure TForm1.BtnNewClick(Sender: TObject);
var
  it: TListItem;
begin
  it := ListView1.Items.Add;
  it.Caption := '新建任务_' + FormatDateTime('hhnnss', Now) + '.dat';
  it.SubItems.Add('文档');
  it.SubItems.Add('0 KB');
  it.SubItems.Add('等待中');
  it.SubItems.Add('0%');
  it.SubItems.Add('刚刚');
  it.Selected := True;
  LabelCount.Caption := Format('%d 项', [ListView1.Items.Count]);
  Log('新建任务：' + it.Caption);
end;

procedure TForm1.BtnStartClick(Sender: TObject);
begin
  if (ListView1.Selected <> nil) and (ListView1.Selected.SubItems.Count >= 4) then
  begin
    ListView1.Selected.SubItems[2] := '下载中';
    ListView1.Selected.SubItems[3] := '准备中';
    Log('开始任务：' + ListView1.Selected.Caption);
  end
  else
    Log('开始：未选中任务');
end;

procedure TForm1.BtnPauseClick(Sender: TObject);
begin
  if (ListView1.Selected <> nil) and (ListView1.Selected.SubItems.Count >= 4) then
  begin
    ListView1.Selected.SubItems[2] := '已暂停';
    Log('暂停任务：' + ListView1.Selected.Caption);
  end
  else
    Log('暂停：未选中任务');
end;

procedure TForm1.BtnRefreshClick(Sender: TObject);
begin
  RefreshList;
  Log('刷新列表：' + LabelCount.Caption);
end;

procedure TForm1.BtnResetFilterClick(Sender: TObject);
begin
  FReady := False;
  EditSearch.Text := '';
  ComboFilter.ItemIndex := 0;
  FReady := True;
  RefreshList;
  Log('已重置筛选：显示 ' + LabelCount.Caption);
end;

procedure TForm1.BtnToggleSearchClick(Sender: TObject);
var
  band: TCoolBand;
begin
  band := CoolBar1.Bands[1];
  band.Visible := not band.Visible;
  PanelSearch.Visible := band.Visible;
  CoolBar1.Invalidate;
  CoolBar1.Update;
  if band.Visible then
    Log('搜索带：已显示（Band[1].Visible=True）')
  else
    Log('搜索带：已隐藏（Band[1].Visible=False，其余带自动重排）');
end;

procedure TForm1.BtnToggleTextClick(Sender: TObject);
begin
  CoolBar1.ShowText := not CoolBar1.ShowText;
  CoolBar1.Invalidate;
  CoolBar1.Update;
  Log('带标题文字：ShowText=' + BoolToStr(CoolBar1.ShowText, True));
end;

procedure TForm1.BtnToggleThemeClick(Sender: TObject);
begin
  CoolBar1.Themed := not CoolBar1.Themed;
  CoolBar1.Invalidate;
  CoolBar1.Update;
  Log('CoolBar 外观：Themed=' + BoolToStr(CoolBar1.Themed, True));
end;

procedure TForm1.ComboGrabChange(Sender: TObject);
begin
  if not FReady or (ComboGrab.ItemIndex < 0) then
    Exit;
  CoolBar1.GrabStyle := TGrabStyle(ComboGrab.ItemIndex);
  CoolBar1.Invalidate;
  Log('抓手样式：GrabStyle=' + ComboGrab.Items[ComboGrab.ItemIndex]);
end;

procedure TForm1.SpinWidthChange(Sender: TObject);
begin
  if not FReady then
    Exit;
  CoolBar1.GrabWidth := SpinWidth.Value;
  CoolBar1.Invalidate;
  Log('抓手宽度：GrabWidth=' + IntToStr(SpinWidth.Value));
end;

procedure TForm1.ChkFixedOrderChange(Sender: TObject);
begin
  if not FReady then
    Exit;
  CoolBar1.FixedOrder := ChkFixedOrder.Checked;
  Log('固定带顺序：FixedOrder=' + BoolToStr(ChkFixedOrder.Checked, True));
end;

procedure TForm1.EditSearchChange(Sender: TObject);
begin
  if not FReady then
    Exit;
  RefreshList;
  Log('搜索条件改变：' + QuotedStr(Trim(EditSearch.Text)) + ' -> ' + LabelCount.Caption);
end;

procedure TForm1.ComboFilterChange(Sender: TObject);
begin
  if not FReady then
    Exit;
  RefreshList;
  if ComboFilter.ItemIndex >= 0 then
    Log('类型筛选：' + ComboFilter.Items[ComboFilter.ItemIndex] + ' -> ' + LabelCount.Caption);
end;

procedure TForm1.ListView1SelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if FReady and Selected and (Item <> nil) then
    StatusBar1.Panels[0].Text := '选中：' + Item.Caption;
end;

end.
