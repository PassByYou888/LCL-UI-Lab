unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, FileCtrl, ShellCtrls, ListFilterEdit, TreeFilterEdit,
  ListViewFilterEdit, LCLType, FileUtil, LazFileUtils;

type
  TForm1 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    LabelPath: TLabel;
    ShellTreeView1: TShellTreeView;
    LabelList: TLabel;
    ShellListView1: TShellListView;
    GroupBox1: TGroupBox;
    LabelFileList: TLabel;
    ListBoxFiles: TListBox;
    FilterComboBox1: TFilterComboBox;
    LabelFilterInfo: TLabel;
    TabSheet2: TTabSheet;
    ListFilterEdit1: TListFilterEdit;
    ListBox1: TListBox;
    TreeFilterEdit1: TTreeFilterEdit;
    TreeView1: TTreeView;
    ListViewFilterEdit1: TListViewFilterEdit;
    ListView1: TListView;
    BtnApplyFilter: TButton;
    BtnClearFilter: TButton;
    LabelHint: TLabel;
    TimerInit: TTimer;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure TimerInitTimer(Sender: TObject);
    procedure ShellTreeView1SelectionChanged(Sender: TObject);
    procedure ListBoxFilesClick(Sender: TObject);
    procedure FilterComboBox1Change(Sender: TObject);
    procedure BtnApplyFilterClick(Sender: TObject);
    procedure BtnClearFilterClick(Sender: TObject);
  private
    FState: Integer;
    FInitialized: Boolean;
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
    procedure FillDemoData;
    procedure FillManualFileList(const ADir: string);
    procedure InitShellAndFiles;
    procedure ApplyFilterSet(const AList, ATree, AListView: string);
    procedure ClearFilters;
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

procedure TForm1.FillDemoData;
var
  Root: TTreeNode;
  LI: TListItem;
  procedure AddLV(const AName, AKind, ADesc: string);
  begin
    LI := ListView1.Items.Add;
    LI.Caption := AName;
    LI.SubItems.Add(AKind);
    LI.SubItems.Add(ADesc);
  end;
begin
  ListFilterEdit1.FilteredListbox := ListBox1;

  TreeView1.Items.BeginUpdate;
  try
    Root := TreeView1.Items.Add(nil, 'LCL 控件');
    TreeView1.Items.AddChild(Root, '基础控件（Button/Label/Edit）');
    TreeView1.Items.AddChild(Root, '表格控件（StringGrid/ValueListEditor）');
    TreeView1.Items.AddChild(Root, '图表控件（TChart/TAChart）');
    TreeView1.Items.AddChild(Root, '树与列表（TreeView/ListView/VST）');
    Root := TreeView1.Items.Add(nil, 'LazControls 扩展');
    TreeView1.Items.AddChild(Root, '过滤器（ListFilterEdit/TreeFilterEdit）');
    TreeView1.Items.AddChild(Root, '分割线（DividerBevel）');
    TreeView1.Items.AddChild(Root, '数字编辑（LazNumEdit）');
    Root := TreeView1.Items.Add(nil, '第三方组件包');
    TreeView1.Items.AddChild(Root, 'VirtualTreeView（TLazVirtualStringTree）');
    TreeView1.Items.AddChild(Root, 'SynEdit（TSynEdit/TSynMemo）');
    TreeView1.FullExpand;
  finally
    TreeView1.Items.EndUpdate;
  end;
  TreeFilterEdit1.FilteredTreeview := TreeView1;

  ListView1.Items.BeginUpdate;
  try
    AddLV('TButton / TLabel / TEdit', 'LCL 基础', '常用');
    AddLV('TStringGrid / TValueListEditor', 'LCL 表格', '常用');
    AddLV('TTreeView / TListView', 'LCL 列表', '常用');
    AddLV('TChart / TAChart', 'TAChartLazarusPkg', '图表');
    AddLV('TListFilterEdit', 'LazControls', '过滤');
    AddLV('TTreeFilterEdit', 'LazControls', '过滤');
    AddLV('TListViewFilterEdit', 'LazControls', '过滤');
    AddLV('TLazVirtualStringTree', 'VirtualTreeView', '高级');
    AddLV('TSynEdit / TSynMemo', 'SynEdit', '代码编辑');
    AddLV('TShellTreeView / TShellListView', 'LCL ShellCtrls', '文件浏览');
  finally
    ListView1.Items.EndUpdate;
  end;
  ListViewFilterEdit1.FilteredListview := ListView1;
  ListViewFilterEdit1.ByAllFields := True;
end;

procedure TForm1.FillManualFileList(const ADir: string);
var
  Info: TSearchRec;
  R: Integer;
begin
  ListBoxFiles.Items.BeginUpdate;
  try
    ListBoxFiles.Items.Clear;
    R := FindFirstUTF8(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile, Info);
    if R = 0 then
    begin
      repeat
        if (Info.Name <> '.') and (Info.Name <> '..') then
        begin
          if (Info.Attr and faDirectory) <> 0 then
            ListBoxFiles.Items.Add('[' + Info.Name + ']')
          else
            ListBoxFiles.Items.Add(Info.Name);
        end;
      until FindNextUTF8(Info) <> 0;
      FindCloseUTF8(Info);
    end;
  finally
    ListBoxFiles.Items.EndUpdate;
  end;
end;

procedure TForm1.InitShellAndFiles;
var
  SampleDir: string;
begin
  SampleDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..\demos\SampleFiles');
  if not DirectoryExists(SampleDir) then
    SampleDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + 'SampleFiles');
  if not DirectoryExists(SampleDir) then
    SampleDir := GetCurrentDir;
  FilterComboBox1.Filter :=
    '所有文件 (*.*)|*.*|' +
    '文本文件 (*.txt)|*.txt|' +
    'Markdown (*.md)|*.md|' +
    'CSV (*.csv)|*.csv';
  FilterComboBox1.ItemIndex := 0;

  FillManualFileList(SampleDir);

  ShellListView1.Root := SampleDir;
  ShellTreeView1.Root := SampleDir;
  ShellTreeView1.Path := SampleDir;
  ShellTreeView1.ShellListView := ShellListView1;
  ShellListView1.ShellTreeView := ShellTreeView1;
  FilterComboBox1.ShellListView := ShellListView1;

  LabelPath.Caption := '当前选择路径：' + ShellTreeView1.Path;
  LabelFilterInfo.Caption := 'Filter 初始：Mask=' + FilterComboBox1.Mask;
  StatusBar1.Panels[0].Text := '文件/过滤控件实验 07';
  SetStatus('ShellListView 目录 = ' + SampleDir +
    '；手动 TListBox 文件数=' + IntToStr(ListBoxFiles.Items.Count));
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FInitialized := False;
  FillDemoData;
  StatusBar1.Panels[0].Text := '文件/过滤控件实验 07';
  SetStatus('正在初始化 Shell 与文件控件');
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  TimerInit.Enabled := True;
end;

procedure TForm1.TimerInitTimer(Sender: TObject);
begin
  TimerInit.Enabled := False;
  InitShellAndFiles;
  FInitialized := True;
  if FState = 2 then
  begin
    PageControl1.ActivePage := TabSheet2;
    ApplyFilterSet('Grid', '图表', 'LCL');
  end
  else if FState = 3 then
  begin
    PageControl1.ActivePage := TabSheet2;
    ApplyFilterSet('控件', '过滤', 'Laz');
  end
  else
  begin
    ClearFilters;
    SetStatus('状态 1：文件/Shell 初始；三个过滤框为空显示全部');
  end;
end;

procedure TForm1.ShellTreeView1SelectionChanged(Sender: TObject);
begin
  LabelPath.Caption := '当前选择路径：' + ShellTreeView1.Path;
  if FInitialized then
    SetStatus('TShellTreeView.OnSelectionChanged：' + ShellTreeView1.Path);
end;

procedure TForm1.ListBoxFilesClick(Sender: TObject);
begin
  if (ListBoxFiles.ItemIndex >= 0) and FInitialized then
    SetStatus('手动 TListBox 选中：' + ListBoxFiles.Items[ListBoxFiles.ItemIndex]);
end;

procedure TForm1.FilterComboBox1Change(Sender: TObject);
begin
  if not FInitialized then Exit;
  if FilterComboBox1.ShellListView <> nil then
  begin
    FilterComboBox1.ShellListView.Mask := FilterComboBox1.Mask;
    FilterComboBox1.ShellListView.Refresh;
  end;
  LabelFilterInfo.Caption := 'Filter 已切换：Mask=' + FilterComboBox1.Mask;
  SetStatus('TFilterComboBox.OnChange：Mask=' + FilterComboBox1.Mask);
end;

procedure TForm1.ApplyFilterSet(const AList, ATree, AListView: string);
begin
  ListFilterEdit1.Text := AList;
  TreeFilterEdit1.Text := ATree;
  ListViewFilterEdit1.Text := AListView;
  StatusBar1.Panels[0].Text := Format('状态 %d：筛选已设置', [FState]);
  SetStatus(Format('List=%s → %d 项；Tree=%s → %d 根；LV=%s → %d 项',
    [AList, ListBox1.Items.Count, ATree, TreeView1.Items.Count, AListView, ListView1.Items.Count]));
end;

procedure TForm1.ClearFilters;
begin
  ListFilterEdit1.Text := '';
  TreeFilterEdit1.Text := '';
  ListViewFilterEdit1.Text := '';
  StatusBar1.Panels[0].Text := '过滤已清空';
  SetStatus(Format('List=%d 项；Tree=%d 节点；LV=%d 项',
    [ListBox1.Items.Count, TreeView1.Items.Count, ListView1.Items.Count]));
end;

procedure TForm1.BtnApplyFilterClick(Sender: TObject);
begin
  ApplyFilterSet('Grid', '图表', 'LCL');
end;

procedure TForm1.BtnClearFilterClick(Sender: TObject);
begin
  ClearFilters;
end;

end.