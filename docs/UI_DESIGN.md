# UI 设计与实验说明

本文说明 `LCL-UI-Lab` 的实验方法、界面组织、控件选择与已验证边界。所有实验都遵循同一条原则：**UI 用 `.lfm` 设计文件 + `.pas` 事件/逻辑成对实现，禁止纯代码拼整页标准控件**。

## 实验方法

- 每个实验是一个独立 Lazarus 4.8/FPC 3.2.2 工程：`LCLAdv_<编号>_<名称>.lpr`、由 `pmmake.pms` 生成的 `.lpi`、`Unit1.lfm`（实验 14 另有三个子窗体）和 `Unit1.pas`。
- 所有窗体都在 `.lfm` 中完整声明控件、布局、锚点、字号与事件名；`.pas` 只保留事件处理、数据绑定与状态切换。
- 实验统一支持 `--state=N` 命令行开关（多数为 1~3，实验 15 含真实鼠标拖放扩展状态），用于无交互产出多种可见状态并截图。
- 正文字号按独立 Demo 标准不低于 12pt（`Font.Height=-16`）；窗口支持拉伸的部分使用 `Anchors` / `Align`。
- 截图由真实运行的程序窗口捕获，存放于 `docs/screenshots/`；README 逐张嵌入并附用途说明。

## 工程与界面清单

### 01 · 01_TreeListEx — TreeView / ListView / ToolBar / Splitter

- 工程入口：`demos/01_TreeListEx/LCLAdv_01_TreeList.lpr`；可执行文件：`bin/LCLAdv_01_TreeList.exe`。
- 涉及的控件：TTreeView、TListView、TToolBar、TToolButton、TPopupMenu、TSplitter、TImageList、TStatusBar。
- 界面用途：多列资源管理器骨架：分类树驱动列表过滤，列点击排序、多选复选框、工具条与弹出菜单联动。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：LCL 4.8 的 TListView 没有 Groups/TListGroup；OnCompare 需按 SortDirection 翻转结果；FormShow 早期设 Checked 要先 HandleNeeded。

### 02 · 02_GridsEx — StringGrid 自绘 / ValueListEditor / HeaderControl

- 工程入口：`demos/02_GridsEx/LCLAdv_02_Grids.lpr`；可执行文件：`bin/LCLAdv_02_Grids.exe`。
- 涉及的控件：TStringGrid、TValueListEditor、THeaderControl、TTrackBar、TProgressBar、TTimer。
- 界面用途：任务看板表格：OnDrawCell 自绘进度条与状态色块，值列表编辑器联动参数，表头点击与进度条刷新。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：TValueListEditor 不可在 LFM 写 ColCount；运行时连续新增多个键会触发 OS Code 6，应在 LFM 预声明 Strings；TTrackBar 的 TickStyle 与 TickMarks 枚举不能混用。

### 03 · 03_InputsEx — 数字 / 日期 / 颜色 / 选项组控件

- 工程入口：`demos/03_InputsEx/LCLAdv_03_Inputs.lpr`；可执行文件：`bin/LCLAdv_03_Inputs.exe`。
- 涉及的控件：TSpinEdit、TFloatSpinEdit、TUpDown、TDateTimePicker、TCalendar、TDateEdit、TColorBox、TColorListBox、TRadioGroup、TCheckGroup。
- 界面用途：参数配置表单：一个窗体集中验证数值、日期、颜色与单复选项的赋值、读取和变更事件。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：TDateTimePicker/TDateEdit 的 Date 是 public 非 published，只能在代码赋值；TLabel 多行需 AutoSize=False；TUpDown 用 Associate 绑定编辑框。

### 04 · 04_LayoutEx — PageControl / FlowPanel / TabControl + Notebook / ScrollBox + Splitter

- 工程入口：`demos/04_LayoutEx/LCLAdv_04_Layout.lpr`；可执行文件：`bin/LCLAdv_04_Layout.exe`。
- 涉及的控件：TPageControl、TTabSheet、TFlowPanel、TDividerBevel、TTabControl、TNotebook、TPage、TScrollBox、TSplitter。
- 界面用途：四种布局方案同窗对照：分页、自动换行流式面板、手工联动的 TabControl+Notebook、可滚动区域加分隔条。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：TNotebook 使用 TPage 而非 TTabSheet；代码切换 ActivePageIndex 后要显式刷新 OnChange；ScrollBox 用 VertScrollBar.Position 控制滚动。

### 05 · 05_VSTEx — VirtualTreeView 多列树与复选框

- 工程入口：`demos/05_VSTEx/LCLAdv_05_VST.lpr`；可执行文件：`bin/LCLAdv_05_VST.exe`。
- 涉及的控件：TLazVirtualStringTree、TVirtualStringTree 数据结构、复选框与懒初始化。
- 界面用途：四类根节点各带三个子任务，演示虚拟节点数据、按列取文本、三态复选框与全选统计。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：Lazarus 4.8 使用 TLazVirtualStringTree 而非 TVirtualStringTree；节点数据必须是裸记录且显式设 CheckType=ctCheckBox；事件处理器必须带 Sender。

### 06 · 06_ChartEx — TAChart 组合图、饼图与数值标签

- 工程入口：`demos/06_ChartEx/LCLAdv_06_Chart.lpr`；可执行文件：`bin/LCLAdv_06_Chart.exe`。
- 涉及的控件：TChart、TBarSeries、TLineSeries、TPieSeries、TAxis、TLegend、TChartTitle。
- 界面用途：三种运营图表状态：柱线组合、带百分比标签的饼图、带数值标签的纯柱状图。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：需引用 TAChartLazarusPkg 与 TAGraph/TASeries 单元；TChart 的轴、图例与标题均可在 LFM 直接声明，系列数据用 Clear/Add 更新。

### 07 · 07_FileFilterEx — 文件浏览与实时过滤控件

- 工程入口：`demos/07_FileFilterEx/LCLAdv_07_FileFilter.lpr`；可执行文件：`bin/LCLAdv_07_FileFilter.exe`。
- 涉及的控件：TShellTreeView、TShellListView、TFilterComboBox、TListBox、TListFilterEdit、TTreeFilterEdit、TListViewFilterEdit。
- 界面用途：演示目录树与文件列表联动、过滤器掩码切换，以及 LazControls 三个 FilterEdit 在输入时实时过滤。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：TFileListBox 在本机构造曾报 OS Code 6，用 TListBox 手工填充替代；示例目录按可执行文件相对路径定位，运行时展示实际路径属正常行为。

### 08 · 08_BasicsEx — 基础输入与显示控件全景

- 工程入口：`demos/08_BasicsEx/LCLAdv_08_Basics.lpr`；可执行文件：`bin/LCLAdv_08_Basics.exe`。
- 涉及的控件：TEdit、TMaskEdit、TComboBox、TCheckBox、TRadioButton、TProgressBar、TTrackBar、TStringGrid、TColorDialog、TFontDialog、TOpenDialog、TImage。
- 界面用途：一页集中验证文本、掩码、下拉、复选、单选、进度与对话框；第二页展示画布与图像显示。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：TComboBox 用 Items.Strings 与 ItemIndex，TStringGrid 适合只读参数表；TLabel 与 TImage 的尺寸需配合 AutoSize=False。

### 09 · 09_SynEditEx — SynEdit 语法高亮与只读面板

- 工程入口：`demos/09_SynEditEx/LCLAdv_09_SynEdit.lpr`；可执行文件：`bin/LCLAdv_09_SynEdit.exe`。
- 涉及的控件：TSynEdit、TSynPythonSyn、TSynXMLSyn、TSynGutterLineNumber、TSynGutterMarks。
- 界面用途：并排两个 SynEdit：Python 可编辑并统计行/字符，XML 设为只读，验证高亮器与生命周期事件。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：使用 SynEdit 包与 TSynPythonSyn/TSynXMLSyn；TSynPasSyn.Create 本机曾报 OS Code 6，Python/XML 高亮器可用；只读属性 ReadOnly=True 生效。

### 10 · 10_MenuActionsEx — 菜单、动作列表与状态联动

- 工程入口：`demos/10_MenuActionsEx/LCLAdv_10_MenuActions.lpr`；可执行文件：`bin/LCLAdv_10_MenuActions.exe`。
- 涉及的控件：TMainMenu、TMenuItem、TActionList、TAction、TToolBar、TSynEdit、TStatusBar。
- 界面用途：用 TActionList 驱动主菜单和工具条：新建、打开、保存、显示日志等动作统一启用状态与最近操作记录。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：TAction.Execute 会同步触发所有订阅的菜单项与按钮；动作的 Caption/Hint/Enabled 一处修改全局生效；日志面板便于观察动作派发顺序。

### 11 · 11_ListViewTreeEx — ListView 多视图与 TreeView 目录

- 工程入口：`demos/11_ListViewTreeEx/LCLAdv_11_ListViewTree.lpr`；可执行文件：`bin/LCLAdv_11_ListViewTree.exe`。
- 涉及的控件：TListView（vsReport / vsList / vsIcon / vsSmallIcon）、TTreeView、TImageList、TSplitter。
- 界面用途：在同一文档管理器内切换报表、复选列表与大图标三种展示，并保持目录树与选中项联动。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：切换 ViewStyle 时列头与图标间距由 LCL 自动处理；vsIcon 需要较大 ImageList；复选状态在切换视图后仍保留。

### 12 · 12_SynEditAdvEx — SynEdit 搜索、书签与只读装饰

- 工程入口：`demos/12_SynEditAdvEx/LCLAdv_12_SynEditAdv.lpr`；可执行文件：`bin/LCLAdv_12_SynEditAdv.exe`。
- 涉及的控件：TSynEdit、TSynSearchEngine、TSynBookmarks、TSynGutterLineNumber。
- 界面用途：在 12 行 Python 文本上验证大小写不敏感搜索、全部替换、书签放置与跳转，以及搜索结果高亮。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：搜索前设置 SearchEngine.Options；书签通过 TSynBookmarks 管理与跳转；替换后同步刷新统计信息。

### 13 · 13_CustomDrawEx — ListBox / ListView 自绘任务面板

- 工程入口：`demos/13_CustomDrawEx/LCLAdv_13_CustomDraw.lpr`；可执行文件：`bin/LCLAdv_13_CustomDraw.exe`。
- 涉及的控件：TListBox（lbOwnerDrawFixed）、TListView（vsReport + OnCustomDrawItem / OnCustomDrawSubItem）、TPaintBox、TTimer。
- 界面用途：自绘任务清单与指标卡：ListBox 画优先级色条与进度，ListView 子项列用自绘绘制状态徽章。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：自绘前先 FillRect 清背景；ListView 的 OnCustomDrawSubItem 需设置 DefaultDraw=False 自行绘制文本；列表刷新用 Invalidate。

### 14 · 14_AnchorDockEx — AnchorDocking 多面板停靠工作区

- 工程入口：`demos/14_AnchorDockEx/LCLAdv_14_AnchorDock.lpr`；可执行文件：`bin/LCLAdv_14_AnchorDock.exe`。
- 涉及的控件：TAnchorDockPanel、TAnchorDockPage、四个窗体单元（主窗、目录树、属性、编辑器）。
- 界面用途：模拟 IDE 的三栏停靠布局：目录树、属性检查器与代码编辑器可切换焦点，状态栏显示当前激活面板。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：需引入 AnchorDocking 包；每个停靠页由独立 .lfm/.pas 窗体承载；面板焦点事件可用于同步状态栏与工具栏。

### 15 · 15_DragDropEx — ListBox / TreeView 拖放重排与真实鼠标拖放

- 工程入口：`demos/15_DragDropEx/LCLAdv_15_DragDrop.lpr`；可执行文件：`bin/LCLAdv_15_DragDrop.exe`。
- 涉及的控件：TListBox、TTreeView、TDragObject、BeginDrag、OnDragOver、OnDragDrop、MouseDown/MouseMove/MouseUp。
- 界面用途：待办列表重排、待办移入已完成、树节点改挂父节点三类拖放；支持程序化状态与真实鼠标拖拽。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：OnDragOver 必须设置 Accept；TreeView 改父节点后要同步 Node.Data 与日志；真实拖放用 MouseMove 触发 BeginDrag(False) 最稳定。

### 16 · 16_VirtualListEx — TListView 虚拟列表 5 万条

- 工程入口：`demos/16_VirtualListEx/LCLAdv_16_VirtualList.lpr`；可执行文件：`bin/LCLAdv_16_VirtualList.exe`。
- 涉及的控件：TListView（OwnerData=True）、OnData、OnDataFind、OnDataStateChange、TStatusBar。
- 界面用途：OwnerData 模式承载 5 万条告警日志：只按可见行取数，支持按级别过滤、序号跳转与倒序浏览。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：OwnerData=True 时不要手动 Items.Add；OnData 通过 Item.Index 从数据源取值；跳转选中后要保证 TopItem 可见并使用 BeginUpdate/EndUpdate。

### 17 · 17_SynEditFoldEx — SynEdit 代码折叠

- 工程入口：`demos/17_SynEditFoldEx/LCLAdv_17_SynEditFold.lpr`；可执行文件：`bin/LCLAdv_17_SynEditFold.exe`。
- 涉及的控件：TSynEdit、TSynGutterCodeFolding、TSynJavaScriptSyn、CodeFold 相关 API。
- 界面用途：JavaScript 源码演示代码折叠槽的展开/折叠、FoldAll、单行折叠与行号跳转，以及 FoldState 状态显示。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：CodeFoldAction 行号存在 off-by-one 现象，按截图与状态验证实际折叠起始行；折叠槽需配合 TSynGutterCodeFolding。

### 18 · 18_SynEditMultiEx — SynEdit 双栏多高亮器与独立折叠

- 工程入口：`demos/18_SynEditMultiEx/LCLAdv_18_SynEditMulti.lpr`；可执行文件：`bin/LCLAdv_18_SynEditMulti.exe`。
- 涉及的控件：两个 TSynMemo、TSynLFMSyn、TSynDiffSyn、TSplitter、独立 TSynGutterCodeFolding。
- 界面用途：左栏 LFM 窗体定义、右栏统一 Diff：同一窗体中两个不同高亮器协同多个独立代码折叠容器。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：TSplitter 在 LCL 4.8 没有 Behavior 属性；双 SynMemo 需分别挂高亮器与折叠槽，避免共享折叠状态。

### 19 · 19_TreeCustomDrawEx — TreeView 高级自绘：进度条、状态徽章与自定义箭头

- 工程入口：`demos/19_TreeCustomDrawEx/LCLAdv_19_TreeCustomDraw.lpr`；可执行文件：`bin/LCLAdv_19_TreeCustomDraw.exe`。
- 涉及的控件：TTreeView（OnAdvancedCustomDrawItem / OnCustomDrawArrow）、TTreeNode.DisplayRect、TStatusBar。
- 界面用途：交付计划树：在 cdPostPaint 阶段叠加进度条与四色状态徽章，并用 OnCustomDrawArrow 替换默认展开箭头。
- 点击路径：启动后在主窗体中切换页签/按钮/列表项，或用 `--state=1|2|3` 重现截图状态。
- 实测要点：OnCustomDrawItem 只触发 cdPrePaint，叠加内容应在 OnAdvancedCustomDrawItem 的 cdPostPaint 绘制；方法内局部变量不要命名 Canvas；TTreeView 无 RowHeight；Graphics 无 RGB 函数需自建。

### 20 · 20_PlotFunctionEx — TPlotFunctionPanel 事件驱动函数绘图

- 工程入口：`demos/20_PlotFunctionEx/LCLAdv_20_PlotFunction.lpr`；可执行文件：`bin/LCLAdv_20_PlotFunction.exe`。
- 涉及的控件：TPlotFunctionPanel、TPlotXAxis/TPlotYAxis、TTrackBar、TRadioGroup、TCheckBox、TStatusBar。
- 界面用途：左栏选择函数预设、调线宽与 Active，右侧实时显示坐标轴、网格与函数曲线；状态栏回显区间与线宽。
- 点击路径：启动后选择左侧预设单选 / 拖动 PlotLineWidth 滑块 / 勾选 Active，或使用 `--state=1|2|3|4` 重现截图状态。
- 实测要点：`lazplotfunction` 包先用 lazbuild 编译；`OnCalcPlot` 为逐像素采样；`Origin/Interval/Ticks/TickMode` 决定坐标范围与刻度；`Caption.Title` 是对象属性；`Active=False` 只画网格。

### 21 · 21_PlotExpressionEx — TPlotExpressionPanel 表达式解析与参数绘图

- 工程入口：`demos/21_PlotExpressionEx/LCLAdv_21_PlotExpression.lpr`；可执行文件：`bin/LCLAdv_21_PlotExpression.exe`。
- 涉及的控件：TPlotExpressionPanel、TFPExpressionParser、TEdit、TRadioGroup、TStatusBar。
- 界面用途：表达式输入框 + a/b/c 参数框 + 预设单选，右侧实时重绘解析结果。
- 点击路径：启动后修改 Expression 或 a/b/c 后点击“应用表达式”，或使用 `--state=1|2|3|4` 重现截图状态。
- 实测要点：`fpexprpars` 默认不注册 `sin/cos/exp`，需 `Identifiers.AddFunction` 自建；非法表达式会在绘制阶段抛异常弹框，UI 先校验；`Identifiers.AddFloatVariable` 改参后需 Invalidate/Repaint。

### 22 · 22_AnchorFloatPersistEx — AnchorDocking 浮动与布局持久化

- 工程入口：`demos/22_AnchorFloatPersistEx/LCLAdv_22_AnchorFloat.lpr`；可执行文件：`bin/LCLAdv_22_AnchorFloat.exe`。
- 涉及的控件：TAnchorDockPanel、TAnchorDockMaster、TXMLConfigStorage、TButton、TStatusBar、TLabel。
- 界面用途：顶部 5 个按钮（浮动属性 / 重新停靠 / 保存布局 / 加载布局 / 重置布局）+ 三栏停靠工作区；状态栏实时显示 `IsFloating` 与布局文件名。
- 点击路径：启动后点“浮动属性”弹出属性面板、“保存布局”写 XML、“重新停靠”回主窗、“加载布局”从 XML 恢复浮动状态、“重置布局”恢复三栏；或使用 `--state=1|2|3|4` 重现截图状态。
- 实测要点：`ManualFloat` 创建顶层 `TAnchorDockHostSite`；保存/加载 XML 需成对使用布局配置与设置配置；加载后状态栏需重新按 `IsFloating` 刷新；浮动窗口运行时改的 Caption/BorderStyle 不随 XML 恢复。

### 23 · 23_LazReportEx — LazReport 报表与内嵌预览

- 工程入口：`demos/23_LazReportEx/LCLAdv_23_LazReport.lpr`；可执行文件：`bin/LCLAdv_23_LazReport.exe`；模板：`demos/23_LazReportEx/report23.lrf`。
- 涉及的控件：TfrReport、TfrBandView、TfrMemoView、TfrDBDataSet、TfrPreview、TBufDataset、TfrHTMExportFilter。
- 界面用途：顶部 4 个按钮（生成预览 / 刷新数据 / 导出 HTML / 适合宽度）+ 内嵌 TfrPreview 预览区 + 3 段状态栏（当前操作、行数与合计、缩放比例）。报表含标题带、页头带、主数据带（每行一个部门）与汇总带（合计实验数、截图数、生成时间）。
- 点击路径：启动后点“生成预览”加载 6 行；点“刷新数据”增至 8 行并重新渲染；“导出 HTML”写出到临时目录并在状态栏显示路径；“适合宽度”切到 PageWidth。或使用 `--state=1|2|3|4` 重现截图状态。
- 实测要点：首次 `TfrReport.Create` 先预热一次避免 OS Code 6；`TBufDataset` 字段运行时创建；`TfrPreview.Zoom := 100` 为 100%；模板按 A4 96dpi（794x1123）坐标设计；导出 HTML 用 `LR_E_HTM` 的 `TfrHTMExportFilter`。

### 24 · 24_TaskDialogEx — TTaskDialog 原生任务对话框

- 工程入口：`demos/24_TaskDialogEx/LCLAdv_24_TaskDialog.lpr`；可执行文件：`bin/LCLAdv_24_TaskDialog.exe`；清单资源：`LCLAdv_24_TaskDialog.manifest/.rc/.res`。
- 涉及的控件：TTaskDialog、TTaskDialogButtons、TTaskDialogProgressBar、TTaskDialogRadioButtonItem、TTimer、TStatusBar。
- 界面用途：左侧 6 个场景按钮（信息确认 / 警告验证 / 命令链接 / 单选任务 / 进度任务 / 查询输入）+ 右侧运行日志（记录打开场景、回调结果与 ModalResult）+ 状态栏；任务对话框用 `TTaskDialog` 组件在 `.lfm` 中声明、在 `.pas` 中按场景配置属性后 `Execute(Handle)`。
- 点击路径：点击任一场景按钮弹出模态任务对话框；关闭后日志显示 `Execute` 返回值、`ModalResult`、验证复选框状态与单选结果；`--state=1..6` 用 600ms 定时器自动触发对应场景复现截图。
- 实测要点：原生与仿真两套外观差异很大，务必嵌入 Common Controls v6 manifest 并在真机截图确认；命令链接描述放 `CommandLinkHint`（不要拼进 Caption，否则原生会用换行拼接且仿真会截断）；进度条用 `tfCallbackTimer + OnTimer`；查询输入 `SimpleQuery` 会走仿真 UI。

### 25 · 25_ChartToolsEx — TAChart 交互分析工具集

- 工程入口：`demos/25_ChartToolsEx/LCLAdv_25_ChartTools.lpr`；可执行文件：`bin/LCLAdv_25_ChartTools.exe`。
- 涉及的控件：TChart、TLineSeries、TChartToolset、TDataPointClickTool、TDataPointHintTool、TZoomDragTool、TPanDragTool、TImage、TTimer、TStatusBar。
- 界面用途：顶部白色标题栏 + 左侧 280px 操作面板（全景重置 / 定位 CPU 峰值 / 隐藏显示内存曲线 / 导出 BMP 并预览 / 清除选中点，下方 TImage 导出预览与等宽日志 TMemo）+ 右侧 880×698 TChart（CPU 蓝线、内存绿线、4 个 ChartTool 在 `.lfm` 的 `TChartToolset` 中声明）+ 底部 3 段状态栏。
- 点击路径：启动后看 24 小时全景；点击“定位 CPU 峰值”视口缩放到 11..19 小时并在 15 小时 88% 画红菱形；点击“隐藏 / 显示 内存曲线”切换 `FSeriesMem.Active`；点击“导出 BMP 并预览”生成 `chart25_export.bmp` 并加载到左侧 `TImage`；点击“清除选中点”移除红菱形；在图中左键单击曲线数据点可写入日志与状态栏；Shift+左键拖拽框选缩放，Ctrl+左键拖拽平移。`--state=1..5` 自动复现前五个状态。
- 实测要点：`TDataPointClickTool` 必须在 `.lfm` 显式 `Shift = [ssLeft]`；程序化视口缩放用 `Chart1.LogicalExtent := DoubleRect(...)` 而不是 `Axis.Range`；`TChart.SaveToBitmapFile` 导出位图；点击工具中 `TDataPointTool(ATool).PointIndex` 与 `TChartSeries(Series).XValue/YValue` 取数据；`TLineSeries.ShowInLegend=False` 可让辅助标记点不进图例。

### 26 · 26_CoolBarEx — TCoolBar 多带工具栏

- 工程入口：`demos/26_CoolBarEx/LCLAdv_26_CoolBar.lpr`；可执行文件：`bin/LCLAdv_26_CoolBar.exe`。
- 涉及的控件：TCoolBar、TCoolBand、TToolBar、TToolButton、TPanel、TEdit、TComboBox、TListView、TSpinEdit、TSplitter、TStatusBar、TImageList、TTimer。
- 界面用途：类下载器主窗。顶部 `TCoolBar` 三个带同排：快捷操作（新建任务/开始/暂停工具条）、搜索与筛选（内嵌搜索框、类型下拉、结果计数）、视图（刷新列表/重置筛选）；左侧 310px 控制面板（隐藏/显示搜索带、隐藏/显示带标题、主题/经典外观、抓手样式下拉、抓手宽度 SpinEdit、固定带顺序 CheckBox、操作日志 Memo）；右侧 `TListView` 报表视图 6 列任务表；底部 3 段状态栏。
- 点击路径：启动看三带同排与 7 条任务；点击“隐藏 / 显示 搜索带”验证 `Band[1].Visible` 切换与其余带重排；点击“隐藏 / 显示 带标题”切换 `ShowText`；点击“切换 主题 / 经典外观”切换 `Themed`；在“抓手样式”选择 `gsGripper` 并调整“抓手宽度”实时观察左侧抓手；勾选“固定带顺序”切换 `FixedOrder`；在顶部搜索框输入关键字或在类型下拉选择“视频”实时过滤列表；工具条“新建任务/开始/暂停/刷新列表/重置筛选”写入日志与状态栏。`--state=1..5` 自动复现对应截图。
- 实测要点：`TCoolBand.Text` 通过 LFM 加载后若未在 Canvas 句柄就绪后重算 `FTextWidth/FTextHeight`，带标题会与带内控件重叠并贴底裁剪；在 `FormShow` 访 `Canvas.Handle`、微调 `Font.Height` 触发 `DoFontChanged` 并重设 Band.Text 可修复。带内顺序为抓取条→图标→标题→控件；三带总宽必须小于客户宽避免换行；`ShowText=False` 同时隐藏带首图标；Band 隐藏会连带隐藏宿主控件并自动重排。 


### 27 · 27_LvlGraphEx — TLvlGraphControl 自动布局依赖图

- 工程入口：`demos/27_LvlGraphEx/LCLAdv_27_LvlGraph.lpr`；可执行文件：`bin/LCLAdv_27_LvlGraph.exe`。
- 涉及的控件：TLvlGraphControl、TLvlGraph、TLvlGraphNode、TLvlGraphEdge、TLvlGraphNodeStyle、TLvlGraphEdgeStyle、TLvlGraphCtrlOptions、TComboBox、TCheckBox、TButton、TMemo、TSplitter、TStatusBar、TTimer。
- 界面用途：深色标题栏 + 左侧 300px 图谱控制台（重新加载示例图、重新自动布局、高亮关键路径、节点形状下拉、直线边/悬停高亮/减少回边复选框、恢复默认选项、事件日志）+ 右侧 `TLvlGraphControl` 白色画布（13 节点 / 19 边发布流水线 DAG）+ 底部 3 段状态栏。
- 点击路径：启动后看自动分层 DAG；点击“高亮关键路径”把 10 条关键边置蓝；在“节点形状”切换 `矩形 lgnsRectangle`/`椭圆 lgnsEllipse`/`无节点 lgnsNone`；勾选“直线边”切换 `EdgeStyle.Shape`；勾选/取消“悬停高亮节点与相邻边”切换 `lgoHighlightNodeUnderMouse` 与 `lgoHighlightEdgeNearMouse`；勾选/取消“减少回边”切换 `lgoReduceBackEdges`；鼠标点击节点更新左侧“当前节点”与状态栏入/出边统计；点击“重新加载示例图”重建图，点击“重新自动布局”重算层级。`--state=1..5` 自动复现对应截图。
- 实测要点：`TLvlGraphControl` 在 LazControls 的 `LvlGraphCtrl` 单元；用 `Graph.GetNode/GetEdge` 建图、`MakeFPColor` 上色并设 `Coloring=lgncNone`；节点高度随度数缩放，统一 `Edge.Weight=1.0` 可稳定高度；含环图用 DFS 分层会错位，应使用无环 DAG；`UpdateScrollBars` 常显滚动条；LFM 的 `TComboBox` 不要写 `Text`（默认 `csDropDown` 会触发 OS Code 6），用 `csDropDownList + ItemIndex`。


### 28 · 28_ToolFlowCanvasEx — 工具流工作台（自绘节点画布 / 工具面板 / 参数检查器 / 运行监视）

- 工程入口：`demos/28_ToolFlowCanvasEx/LCLAdv_28_ToolFlow.lpr`；可执行文件：`bin/LCLAdv_28_ToolFlow.exe`。
- 涉及的控件：TPaintBox、TPanel、TListBox（lbOwnerDrawFixed + OnDrawItem）、TValueListEditor、TListView、TProgressBar、TMemo、TEdit、TSplitter、TStatusBar、TButton、TTimer。
- 界面用途：1400×860 工具流工作台。顶部深色页头 60px + 48px 工具栏（运行/暂停/停止/撤销/重做/删除/适应画布/缩小/缩放比例/放大/操作提示）；左 220px 工具面板（“工具面板”标题、计数、搜索框、13 个工具的自绘列表、拖放提示）；中间自绘画布（点阵网格、圆角节点卡、贝塞尔连线、运行状态进度、左上工作流标签、右下 184×114 小地图与视口框、左下操作提示）；右 310px 参数检查器（TValueListEditor 动态属性行）+ 运行监视（摘要、进度条、4 列执行列表）+ 日志 Memo；底部 3 段状态栏。
- 点击路径：启动看 7 节点 / 8 连线“内容生产自动化”工作流与“LLM 摘要”选中态；从左栏拖工具到画布（或双击工具）添加节点；滚轮缩放、中键平移、点击“适应画布”复位；点节点选中、Ctrl+点击多选、空白拖框选、拖动节点（12px 吸附，Alt 自由）；拖动节点右侧端口到另一节点出线，成环/重复/自连会被拒绝并在日志提示；选中节点或连线后按“删除”/Del；工具栏“撤销/重做”或 Ctrl+Z/Ctrl+Y；右侧检查器可改节点名称、超时(秒)、重试次数（后两项点击出下拉候选）与参数摘要，非法值被 OnValidate 拦截并回写；点击“运行”开始 `TimerRun` 90ms 步进模拟，支持暂停/继续/停止；左栏搜索“通知”只剩 1 项，添加并连接“发布站点→发送通知”；点击小地图跳转视口。`--state=1..6` 自动复现对应截图。
- 实测要点：工具流产品 UI 不必全自绘，标准侧栏 + `TPaintBox` 主画布即可；拖放宿主用覆盖画布的 `TPanel`，坐标先转世界坐标再吸附；`TListBox` 自绘固定 `ItemHeight`，`AddObject` 存 `idx+1`；`TValueListEditor` 作为检查器时用 `ItemProps.ReadOnly/EditStyle` + `OnGetPickList` + `OnValidate`，值列空间受键列自适应影响；`TPaintBox` 用 `TBitmap` 双缓冲；鼠标交互用状态机；连线用可达性判环 + Kahn 拓扑排序；撤销/重做快照栈；滚轮坐标用 `Mouse.CursorPos` + `ScreenToClient`；ListView 状态列需容纳“运行 62%”；日志 Memo 开 WordWrap；截图状态等 `Timer1` 拿真实尺寸后 FitView。


### 29 · 29_CommandPaletteEx — 命令面板与通知中心（Ctrl+K / 模糊搜索 / 通知队列）

- 工程入口：`demos/29_CommandPaletteEx/LCLAdv_29_CommandPalette.lpr`；可执行文件：`bin/LCLAdv_29_CommandPalette.exe`。
- 涉及的控件：TPanel（浮层卡片）、TListView、TListBox（lbOwnerDrawFixed + OnDrawItem）、TEdit（TextHint + OnKeyDown）、TComboBox、TProgressBar、TStatusBar、TTimer、TButton、TLabel。
- 界面用途：1280×800 工具流工作台。顶部深色页头 64px（品牌标题 + 副标题 + 绿色快捷键徽标 “Ctrl + K 唤出命令面板”）+ 56px 工具栏（打开命令面板 / 通知队列演示 / 分类筛选下拉 / 重置工作区 / 操作提示）；左 300px 工作台概览（今日执行 12 / 可用命令 29 / 最近命令 4 + 最近一次说明）、最近执行列表（命令 / 时间 2 列，双击重跑）与快捷操作（运行工作流 / 构建发布包 / 发布到站点）；中区 `ListViewCheat` 4 列（快捷键 / 命令 / 分类 / 说明）展示 29 条命令，标题栏显示“当前显示 N / 29 条命令”；右上角浮层 `PanelToast`（360×96：6px 色条 + 标题 + 消息 + 进度条，默认隐藏）；居中浮层 `PanelPalette`（700×470：深色标题栏、搜索框、命中计数、自绘候选表、底部键盘提示，默认隐藏）；底部 3 段状态栏（就绪/分类提示、最近执行、快捷键）。
- 点击路径：启动即看到 29 条命令速查表与选中“发布到站点”；点击“打开命令面板”或按 Ctrl+K 弹出面板，输入“发布”实时过滤为 4 条，输入“运行”为 7 条，↑/↓ 选择、Enter 执行、Esc 关闭；在速查表用“分类筛选”切到“运行”只剩 5 条，双击任意行执行命令；点击“通知队列演示”或快捷按钮触发右上角通知卡，进度条倒计时结束后自动展示队列下一条；点击“重置工作区”恢复初始最近执行与统计。`--state=1..6` 自动复现对应截图。
- 实测要点：工具流桌面软件可复用“Ctrl+K 命令面板 + 自绘候选列表 + 右上角队列 Toast”模式：`TPanel + TEdit + lbOwnerDrawFixed 的 TListBox` 足够做出成熟观感；`.lfm` 必须与 `.pas` 成对并确认 `{$R *.lfm}` 存在；`TStatusBar` 记得 `SimplePanel=False` 并排在 alClient 主面板之前；`TPanel` 无 `Layout` 属性；空查询截图时把焦点交给列表让 `TextHint` 保持可见；候选评分覆盖多字段并支持子序列匹配，空查询按最近命令置顶；Toast 队列字符串打包 `#1` 分隔并按 Timer 递减进度条。


### 30 · 30_WorkflowOutlineEx — 流程大纲与状态编辑器（TreeView 多选 / 就地重命名 / OwnerDraw 状态下拉）

- 工程入口：`demos/30_WorkflowOutlineEx/LCLAdv_30_WorkflowOutline.lpr`；可执行文件：`bin/LCLAdv_30_WorkflowOutline.exe`。
- 涉及的控件：TTreeView（自定义 `TTreeNode` 子类、多选、整行选中、状态图标、就地编辑）、TComboBox（`csOwnerDrawFixed` 自绘双行下拉）、TProgressBar、TPanel、TEdit、TMemo、TStatusBar、TImageList、TTimer、TButton、TLabel、TShape。
- 界面用途：1280×800 浅色工具流“流程大纲与状态编辑器”。68px 深色页头（标题“流程大纲与状态编辑器”、副标题“TreeView 自定义节点类 · 多选 · 就地重命名 · 状态图标 · OwnerDraw 下拉 · 阶段汇总”、右上“F2 重命名 · Space 切换状态”徽标）；52px 工具栏（重命名 F2 / 切换状态 / 标记完成 / 展开全部 / 折叠全部 / 重置，右侧提示“Ctrl / Shift 多选 · 批量修改状态与进度”）；4 个指标卡（任务节点 11 / 运行中 2 / 阻塞 2 / 已完成 1）；左侧白卡“发布流水线大纲”（根 `v1.9.0 发布流水线`、4 个阶段、11 个任务，四色状态圆点）；右侧白卡“节点检查器”（选中节点名称、选中数/批量提示、状态 OwnerDraw 下拉、完成度进度条与百分比、负责人编辑框、状态图例、只读日志 Memo、底部说明）；底部 3 段状态栏。
- 点击路径：启动默认展开全部阶段并选中“实现实验 30 控件”，右侧显示运行中 42%；按住 Ctrl 点选“确认实验清单 / 构建 Windows x64 包 / 归档 G 盘与知识库”呈现 3 行多选，右侧显示“已选 3 项 · 批量应用”；按 F2 或点“重命名 F2”在树节点上打开就地编辑框（文本全选，Enter 提交、Esc 取消）；在“状态（自绘下拉）”切换状态或点“切换状态”，多选后点“标记完成”批量设已完成并自动 100%；“展开全部 / 折叠全部”控制阶段展开，折叠后阶段行保留汇总圆点；点“重置”恢复初始流水线。`--state=1..6` 自动复现六张截图。
- 实测要点：层级任务大纲用 `TTreeView` + `OnCreateNodeClass` 自定义节点类即可实现业务字段（负责人/状态/进度）而不依赖额外树控件；`MultiSelect + MultiSelectStyle=[msControlSelect,msShiftSelect]` + `RowSelect=True` 提供整行多选，遍历时同时看 `Selected` 与 `MultiSelected`；`StateImages` + `StateIndex` 用 18×18 位图清单画状态圆点；`OnEditing` 可拒绝根节点编辑，`OnEdited` 的 `var S` 适合直接校验名称；状态检查器用 `csOwnerDrawFixed` + `ItemHeight=46` + `OnDrawItem/OnMeasureItem` 做双行彩色下拉；阶段/根状态由叶子自动汇总，避免用户误改；LFM 里不要给 `TTreeView/TComboBox` 写 `DoubleBuffered`，`EditText` 返回值只看调用前状态、要用 `IsEditing` 判断，`TProgressBar` 无 `BarColor`，`DrawText` 改 `TextRect`，TreeView 设 `ScrollBars=ssVertical`，Memo 设 `WordWrap=True`。


## 设计经验总结

- **设计文件优先**：先在 `.lfm` 写完整控件树与事件名，再写 `.pas`；每个事件对象名必须在 `TForm1` 的 published 字段中同名声明。
- **控件能力边界要实测**：LCL 与 Delphi VCL 存在大量细节差异（如 `TListView` 无 Groups、`TSplitter` 无 Behavior、`TTreeView` 无 RowHeight、`TLazVirtualStringTree` 命名不同），不能照搬 Delphi 代码。
- **复杂列表优先 OwnerData / 虚拟树**：实验 16 证明 `TListView.OwnerData=True` 可流畅承载 5 万条记录；实验 05 的 VirtualTreeView 适合多列、复选框和懒加载子节点。
- **自绘要选对事件阶段**：ListBox/ListView 用 `OnDrawItem` / `OnCustomDraw*`；TreeView 的叠加内容必须在 `OnAdvancedCustomDrawItem` 的 `cdPostPaint` 阶段绘制。
- **编辑器组合**：SynEdit 的高亮器、搜索、书签、代码折叠可组合；多栏时应使用两个 TSynMemo 与独立折叠槽。
- **布局与停靠**：常规页面用 `TPageControl` / `TFlowPanel` / `TScrollBox`；类 IDE 工作区用 `AnchorDocking`。
- **任务对话框与对话框体系**：系统级确认/警告/进度交互优先 `TTaskDialog`（原生 TaskDialog）：标题用 `Title`、正文用 `Text`、补充说明用 `ExpandedText`、底部提示用 `FooterText`；必须带 Common Controls v6 manifest 才能启用原生外观和命令链接说明，否则会静默回退到 LCL 仿真版本。
- **图表交互**：`TChart` 只用基础系列不够，交互分析优先在 `.lfm` 声明 `TChartToolset` 并挂 `TDataPointClickTool`（记得 `Shift=[ssLeft]`）、`TDataPointHintTool`、`TZoomDragTool`、`TPanDragTool`；程序化缩放用 `LogicalExtent := DoubleRect(...)`，导出用 `SaveToBitmapFile`；选中的点可用单独 `TLineSeries`（`ShowLines=False`、红色菱形、`ShowInLegend=False`）叠加显示。
- **多带工具栏**：类迅雷/浏览器主窗的顶部工具区可用 `TCoolBar` + 多个 `TCoolBand` 混排工具条与内嵌搜索面板；务必在 `FormShow` 触发 `TCoolBar` 的文字度量刷新（`Canvas.Handle` + 轻调 `Font.Height` + 重设 Band.Text），并按可见 Band 总宽不超过客户宽来分配宽度，避免标题重叠与意外换行。
- **报表与打印**：LazReport 用 `TfrReport` + `.lrf`（`TfrBandView` band + `TfrMemoView` 文本/字段）+ `TfrDBDataSet` 绑定数据集 + `TfrPreview` 内嵌预览，`ExportTo` 可导 HTML 等；本机注意 `TfrReport` 首次创建预热与 `TBufDataset` 字段运行时建。
- **工具流/节点编辑器**：采用“标准 LCL 侧栏（自绘列表 + TValueListEditor 检查器 + TListView 执行表 + TMemo 日志）+ TPaintBox 自绘画布”的组合；画布用世界/屏幕坐标变换与 `TBitmap` 双缓冲，拖放挂宿主 `TPanel`，鼠标交互用状态机，连线用 BFS 判环 + Kahn 拓扑排序，撤销/重做用快照栈；这比纯自绘整窗更容易维护，也更贴近真实桌面工具。
- **命令面板与通知中心**：工具流/IDE 类桌面软件可直接复用“Ctrl+K 命令面板（`TPanel` 浮层 + `TEdit.TextHint` + 自绘 `TListBox` 候选）+ 右上角队列 Toast（色条 + 标题 + 消息 + `TProgressBar` 倒计时）”模式；注意 `.lfm` 必须有 `{$R *.lfm}` 才会链接窗体资源，`TPanel` 没有 `Layout` 属性，`TStatusBar` 必须显式 `SimplePanel=False` 且排在 alClient 面板之前，改 `.lfm` 后要 `lazbuild -B` 重编资源。

- **流程大纲与状态检查器**：工具流中“阶段 → 任务”的层级大纲优先用 `TTreeView` + `OnCreateNodeClass` 自定义 `TTreeNode` 子类承载业务字段，配 `StateImages` 状态圆点、`RowSelect` 整行高亮、`MultiSelect` + `MultiSelectStyle=[msControlSelect,msShiftSelect]` 多选批量改状态、`OnEditing/OnEdited` 就地重命名；右侧检查器用 `csOwnerDrawFixed` + `OnDrawItem/OnMeasureItem` 做彩色双行状态下拉；仅叶子可编辑，阶段/根自动汇总；注意 LCL 4.8 的 `TTreeView/TComboBox` 无 published `DoubleBuffered`，`TTreeNode.EditText` 返回值不是成功标志（看 `TreeOutline.IsEditing`），`TProgressBar` 无 `BarColor`，`DrawText` 用 `Canvas.TextRect` 替代。
