unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, DividerBevel, LCLType;

type
  TForm1 = class(TForm)
    StatusBar1: TStatusBar;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    LabelFlowTitle: TLabel;
    FlowPanel1: TFlowPanel;
    BtnFlow1: TButton;
    BtnFlow2: TButton;
    BtnFlow3: TButton;
    BtnFlow4: TButton;
    BtnFlow5: TButton;
    BtnFlow6: TButton;
    BtnFlow7: TButton;
    BtnFlow8: TButton;
    CheckBoxFlow: TCheckBox;
    BtnFlow9: TButton;
    DividerBevel1: TDividerBevel;
    LabelLayoutNote: TLabel;
    TabSheet2: TTabSheet;
    TabControl1: TTabControl;
    Notebook1: TNotebook;
    PageOverview: TPage;
    LabelOverview: TLabel;
    PanelOverview: TPanel;
    PageParams: TPage;
    LabelParams: TLabel;
    PanelParams: TPanel;
    PageLog: TPage;
    LabelLog: TLabel;
    ListBoxLog: TListBox;
    TabSheet3: TTabSheet;
    ScrollBox1: TScrollBox;
    ScrollContent: TPanel;
    LabelScrollTitle: TLabel;
    RowPanel1: TPanel;
    RowPanel2: TPanel;
    RowPanel3: TPanel;
    RowPanel4: TPanel;
    RowPanel5: TPanel;
    RowPanel6: TPanel;
    RowPanel7: TPanel;
    RowPanel8: TPanel;
    RowPanel9: TPanel;
    RowPanel10: TPanel;
    RowPanel11: TPanel;
    RowPanel12: TPanel;
    Splitter1: TSplitter;
    PanelSplitRight: TPanel;
    GroupBoxSplitInfo: TGroupBox;
    LabelSplitInfo: TLabel;
    TimerInit: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure TimerInitTimer(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
    procedure TabControl1Change(Sender: TObject);
    procedure FlowButtonClick(Sender: TObject);
  private
    FState: Integer;
    FInitialized: Boolean;
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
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

procedure TForm1.FormCreate(Sender: TObject);
begin
  FInitialized := False;
  LabelLayoutNote.Caption :=
    '本页验证：' + LineEnding +
    '1) TPageControl 的 ActivePageIndex 与 OnChange 事件；' + LineEnding +
    '2) TFlowPanel 的 AutoWrap + FlowStyle 自动流动布局；' + LineEnding +
    '3) LazControls 包中的 TDividerBevel 标题分割线；' + LineEnding +
    '4) 点击任意 FlowPanel 按钮，状态栏会显示按钮标题。';
  LabelSplitInfo.Caption :=
    'TSplitter 的 Align = alLeft，位于 TScrollBox 与右侧面板之间。' + LineEnding + LineEnding +
    '拖动分隔条可调整左侧 TScrollBox 的宽度，右侧 Panel 会自动填满剩余区域。' + LineEnding + LineEnding +
    'TScrollBox 内的 ScrollContent 高度 880px，大于视口高度，因此自动出现垂直滚动条。' + LineEnding + LineEnding +
    '状态 3 会将 ScrollBox 宽度改小到 360px 并滚动到中部，验证两个行为同时生效。';
  StatusBar1.Panels[0].Text := '当前页面：1. 页面容器与 FlowPanel';
  SetStatus('就绪：可切换选项卡、点击 FlowPanel 按钮、拖动分隔条');
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  TimerInit.Enabled := True;
end;

procedure TForm1.TimerInitTimer(Sender: TObject);
begin
  TimerInit.Enabled := False;
  FInitialized := True;
  if FState = 2 then
  begin
    PageControl1.ActivePageIndex := 1;
    PageControl1Change(PageControl1);
    TabControl1.TabIndex := 1;
    TabControl1Change(TabControl1);
    SetStatus('状态 2：PageControl 与 TabControl 均切到第 2 页（参数）');
  end
  else if FState = 3 then
  begin
    PageControl1.ActivePageIndex := 2;
    PageControl1Change(PageControl1);
    ScrollBox1.Width := 360;
    ScrollBox1.VertScrollBar.Position := 260;
    TabControl1.TabIndex := 2;
    TabControl1Change(TabControl1);
    SetStatus('状态 3：ScrollBox 360px + 滚动 260px；Notebook 第 3 页已同步');
  end
  else
    SetStatus('就绪：PageControl 第 1 页 / FlowPanel 自动换行 / 默认布局');
end;

procedure TForm1.PageControl1Change(Sender: TObject);
begin
  if PageControl1.ActivePage <> nil then
    StatusBar1.Panels[0].Text := '当前页面：' + PageControl1.ActivePage.Caption;
  if not FInitialized then
    Exit;
  if (PageControl1.ActivePage = TabSheet2) and (TabControl1 <> nil) and (Notebook1 <> nil) then
  begin
    Notebook1.PageIndex := TabControl1.TabIndex;
    SetStatus(Format('PageControl 切换到第 2 页，Notebook 当前页 = %d', [Notebook1.PageIndex]));
  end
  else
    SetStatus('PageControl.OnChange：' + PageControl1.ActivePage.Caption);
end;

procedure TForm1.TabControl1Change(Sender: TObject);
begin
  if Notebook1 = nil then
    Exit;
  if (TabControl1.TabIndex >= 0) and (TabControl1.TabIndex < Notebook1.PageCount) then
    Notebook1.PageIndex := TabControl1.TabIndex;
  if FInitialized then
    SetStatus(Format('TTabControl.TabIndex = %d → Notebook.PageIndex = %d (%s)',
      [TabControl1.TabIndex, Notebook1.PageIndex, TabControl1.Tabs[TabControl1.TabIndex]]));
end;

procedure TForm1.FlowButtonClick(Sender: TObject);
begin
  if Sender is TButton then
    SetStatus('FlowPanel 按钮点击：' + TButton(Sender).Caption);
end;

end.