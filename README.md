# LCL-UI-Lab

> 面向 Lazarus 4.8 + FPC 3.2.2（LCL）的 UI 控件实证与研究型项目：30 个可编译的 `.lfm + .pas` 实验工程与 122 张实跑截图，沉淀高级控件的属性、事件、可复用写法与踩坑。

中文版：[README.md](README.md) ｜ English: [README_en.md](README_en.md)

- 展示与项目页：<https://zpascal.net/project.html?id=lcl-ui-lab>
- 源码仓库：<https://github.com/PassByYou888/LCL-UI-Lab> · 镜像：<https://gitee.com/passbyyou888/lcl-ui-lab>
- 下载入口：[zpascal.net 项目页](https://zpascal.net/project.html?id=lcl-ui-lab) · [GitHub Releases](https://github.com/PassByYou888/LCL-UI-Lab/releases) · [Gitee Releases](https://gitee.com/passbyyou888/lcl-ui-lab/releases)
- 社区与共建：[Z 系共同用户邀请函](https://zpascal.net/join.html) · [邀请帖](https://zpascal.net/forum/t/12)

## 它能做什么

- 给 Lazarus/FPC 开发者提供 30 个直接可编译、可改、可复制的 LCL 高级控件实验工程。
- 每个实验都用 `.lfm` 设计文件与 `.pas` 逻辑成对实现，并配 2~6 张真实运行截图和逐条实测结论。
- 覆盖树/列表/表格、虚拟树与 5 万条虚拟列表、TAChart 图表与交互工具集、文件过滤、SynEdit 高亮/搜索/书签/折叠、菜单动作、自绘、AnchorDocking 停靠与拖放、LazReport 报表、TTaskDialog 原生任务对话框、TAChart 图表工具集、TCoolBar 多带工具栏、跨阶段流程大纲树与 OwnerDraw 状态下拉、自绘状态检查器。
- 适合谁：准备做 Lazarus/FPC 桌面 UI 的开发者、需要给 AI 或新人一套可接手 UI 范本的团队。

## 快速开始

```powershell
# 1. 预览 PascalMake 将管理的 30 个工程
pmmake pmmake.pms --dry-run
# 2. 由 pmmake.pms 生成/矫正 .lpi 工程文件
pmmake pmmake.pms
# 3. Release 模式全量重建全部 30 个实验
pmmake pmmake.pms --build --mode=Release --rebuild
# 4. 运行任一实验并切换截图状态
.\bin\LCLAdv_19_TreeCustomDraw.exe --state=1
```

要求本机安装 Lazarus 4.8 或更新版本（含 LazReport、SynEdit、LazControls、AnchorDocking、DateTimeCtrls、TAChart、laz.virtualtreeview_package 包）及 PascalMake。

## 仓库结构

- `demos/` — 30 个独立实验工程（`.lpr`、`.lfm`、`.pas`、由 pmmake 生成的 `.lpi`）与实验 07 使用的 `SampleFiles/`。
- `docs/screenshots/` — 122 张真实运行截图。
- `docs/UI_DESIGN.md` — 实验方法、界面用途、点击路径与设计经验。
- `docs/EXPERIMENTS.md` — 30 个实验的控件、事件、属性与踩坑清单。
- `docs/PLATFORM_COMPATIBILITY.md` — 已验证与未验证平台边界。
- `docs/validation/20261228-lcl-font-dpi-fix/` — LCL 字体与 DPI 修复后的抽样编译实跑报告（43 个工程 / 33 个编译通过 / 32 个窗口目检）及 32 张单窗口截图。
- `source-data/lab-manifest.json` — 实验与截图说明的结构化清单。
- `pmmake.pms` — 全部 30 个工程的唯一构建源头。
- `llms.txt` — 面向大语言模型的项目速查入口。

## 实验一览

- **01 TreeView / ListView / ToolBar / Splitter**：多列资源管理器骨架：分类树驱动列表过滤，列点击排序、多选复选框、工具条与弹出菜单联动。 控件：TTreeView、TListView、TToolBar、TToolButton、TPopupMenu、TSplitter、TImageList、TStatusBar。实测要点：LCL 4.8 的 TListView 没有 Groups/TListGroup；OnCompare 需按 SortDirection 翻转结果；FormShow 早期设 Checked 要先 HandleNeeded。 工程：`demos/01_TreeListEx/LCLAdv_01_TreeList.lpr`。
- **02 StringGrid 自绘 / ValueListEditor / HeaderControl**：任务看板表格：OnDrawCell 自绘进度条与状态色块，值列表编辑器联动参数，表头点击与进度条刷新。 控件：TStringGrid、TValueListEditor、THeaderControl、TTrackBar、TProgressBar、TTimer。实测要点：TValueListEditor 不可在 LFM 写 ColCount；运行时连续新增多个键会触发 OS Code 6，应在 LFM 预声明 Strings；TTrackBar 的 TickStyle 与 TickMarks 枚举不能混用。 工程：`demos/02_GridsEx/LCLAdv_02_Grids.lpr`。
- **03 数字 / 日期 / 颜色 / 选项组控件**：参数配置表单：一个窗体集中验证数值、日期、颜色与单复选项的赋值、读取和变更事件。 控件：TSpinEdit、TFloatSpinEdit、TUpDown、TDateTimePicker、TCalendar、TDateEdit、TColorBox、TColorListBox、TRadioGroup、TCheckGroup。实测要点：TDateTimePicker/TDateEdit 的 Date 是 public 非 published，只能在代码赋值；TLabel 多行需 AutoSize=False；TUpDown 用 Associate 绑定编辑框。 工程：`demos/03_InputsEx/LCLAdv_03_Inputs.lpr`。
- **04 PageControl / FlowPanel / TabControl + Notebook / ScrollBox + Splitter**：四种布局方案同窗对照：分页、自动换行流式面板、手工联动的 TabControl+Notebook、可滚动区域加分隔条。 控件：TPageControl、TTabSheet、TFlowPanel、TDividerBevel、TTabControl、TNotebook、TPage、TScrollBox、TSplitter。实测要点：TNotebook 使用 TPage 而非 TTabSheet；代码切换 ActivePageIndex 后要显式刷新 OnChange；ScrollBox 用 VertScrollBar.Position 控制滚动。 工程：`demos/04_LayoutEx/LCLAdv_04_Layout.lpr`。
- **05 VirtualTreeView 多列树与复选框**：四类根节点各带三个子任务，演示虚拟节点数据、按列取文本、三态复选框与全选统计。 控件：TLazVirtualStringTree、TVirtualStringTree 数据结构、复选框与懒初始化。实测要点：Lazarus 4.8 使用 TLazVirtualStringTree 而非 TVirtualStringTree；节点数据必须是裸记录且显式设 CheckType=ctCheckBox；事件处理器必须带 Sender。 工程：`demos/05_VSTEx/LCLAdv_05_VST.lpr`。
- **06 TAChart 组合图、饼图与数值标签**：三种运营图表状态：柱线组合、带百分比标签的饼图、带数值标签的纯柱状图。 控件：TChart、TBarSeries、TLineSeries、TPieSeries、TAxis、TLegend、TChartTitle。实测要点：需引用 TAChartLazarusPkg 与 TAGraph/TASeries 单元；TChart 的轴、图例与标题均可在 LFM 直接声明，系列数据用 Clear/Add 更新。 工程：`demos/06_ChartEx/LCLAdv_06_Chart.lpr`。
- **07 文件浏览与实时过滤控件**：演示目录树与文件列表联动、过滤器掩码切换，以及 LazControls 三个 FilterEdit 在输入时实时过滤。 控件：TShellTreeView、TShellListView、TFilterComboBox、TListBox、TListFilterEdit、TTreeFilterEdit、TListViewFilterEdit。实测要点：TFileListBox 在本机构造曾报 OS Code 6，用 TListBox 手工填充替代；示例目录按可执行文件相对路径定位，运行时展示实际路径属正常行为。 工程：`demos/07_FileFilterEx/LCLAdv_07_FileFilter.lpr`。
- **08 基础输入与显示控件全景**：一页集中验证文本、掩码、下拉、复选、单选、进度与对话框；第二页展示画布与图像显示。 控件：TEdit、TMaskEdit、TComboBox、TCheckBox、TRadioButton、TProgressBar、TTrackBar、TStringGrid、TColorDialog、TFontDialog、TOpenDialog、TImage。实测要点：TComboBox 用 Items.Strings 与 ItemIndex，TStringGrid 适合只读参数表；TLabel 与 TImage 的尺寸需配合 AutoSize=False。 工程：`demos/08_BasicsEx/LCLAdv_08_Basics.lpr`。
- **09 SynEdit 语法高亮与只读面板**：并排两个 SynEdit：Python 可编辑并统计行/字符，XML 设为只读，验证高亮器与生命周期事件。 控件：TSynEdit、TSynPythonSyn、TSynXMLSyn、TSynGutterLineNumber、TSynGutterMarks。实测要点：使用 SynEdit 包与 TSynPythonSyn/TSynXMLSyn；TSynPasSyn.Create 本机曾报 OS Code 6，Python/XML 高亮器可用；只读属性 ReadOnly=True 生效。 工程：`demos/09_SynEditEx/LCLAdv_09_SynEdit.lpr`。
- **10 菜单、动作列表与状态联动**：用 TActionList 驱动主菜单和工具条：新建、打开、保存、显示日志等动作统一启用状态与最近操作记录。 控件：TMainMenu、TMenuItem、TActionList、TAction、TToolBar、TSynEdit、TStatusBar。实测要点：TAction.Execute 会同步触发所有订阅的菜单项与按钮；动作的 Caption/Hint/Enabled 一处修改全局生效；日志面板便于观察动作派发顺序。 工程：`demos/10_MenuActionsEx/LCLAdv_10_MenuActions.lpr`。
- **11 ListView 多视图与 TreeView 目录**：在同一文档管理器内切换报表、复选列表与大图标三种展示，并保持目录树与选中项联动。 控件：TListView（vsReport / vsList / vsIcon / vsSmallIcon）、TTreeView、TImageList、TSplitter。实测要点：切换 ViewStyle 时列头与图标间距由 LCL 自动处理；vsIcon 需要较大 ImageList；复选状态在切换视图后仍保留。 工程：`demos/11_ListViewTreeEx/LCLAdv_11_ListViewTree.lpr`。
- **12 SynEdit 搜索、书签与只读装饰**：在 12 行 Python 文本上验证大小写不敏感搜索、全部替换、书签放置与跳转，以及搜索结果高亮。 控件：TSynEdit、TSynSearchEngine、TSynBookmarks、TSynGutterLineNumber。实测要点：搜索前设置 SearchEngine.Options；书签通过 TSynBookmarks 管理与跳转；替换后同步刷新统计信息。 工程：`demos/12_SynEditAdvEx/LCLAdv_12_SynEditAdv.lpr`。
- **13 ListBox / ListView 自绘任务面板**：自绘任务清单与指标卡：ListBox 画优先级色条与进度，ListView 子项列用自绘绘制状态徽章。 控件：TListBox（lbOwnerDrawFixed）、TListView（vsReport + OnCustomDrawItem / OnCustomDrawSubItem）、TPaintBox、TTimer。实测要点：自绘前先 FillRect 清背景；ListView 的 OnCustomDrawSubItem 需设置 DefaultDraw=False 自行绘制文本；列表刷新用 Invalidate。 工程：`demos/13_CustomDrawEx/LCLAdv_13_CustomDraw.lpr`。
- **14 AnchorDocking 多面板停靠工作区**：模拟 IDE 的三栏停靠布局：目录树、属性检查器与代码编辑器可切换焦点，状态栏显示当前激活面板。 控件：TAnchorDockPanel、TAnchorDockPage、四个窗体单元（主窗、目录树、属性、编辑器）。实测要点：需引入 AnchorDocking 包；每个停靠页由独立 .lfm/.pas 窗体承载；面板焦点事件可用于同步状态栏与工具栏。 工程：`demos/14_AnchorDockEx/LCLAdv_14_AnchorDock.lpr`。
- **15 ListBox / TreeView 拖放重排与真实鼠标拖放**：待办列表重排、待办移入已完成、树节点改挂父节点三类拖放；支持程序化状态与真实鼠标拖拽。 控件：TListBox、TTreeView、TDragObject、BeginDrag、OnDragOver、OnDragDrop、MouseDown/MouseMove/MouseUp。实测要点：OnDragOver 必须设置 Accept；TreeView 改父节点后要同步 Node.Data 与日志；真实拖放用 MouseMove 触发 BeginDrag(False) 最稳定。 工程：`demos/15_DragDropEx/LCLAdv_15_DragDrop.lpr`。
- **16 TListView 虚拟列表 5 万条**：OwnerData 模式承载 5 万条告警日志：只按可见行取数，支持按级别过滤、序号跳转与倒序浏览。 控件：TListView（OwnerData=True）、OnData、OnDataFind、OnDataStateChange、TStatusBar。实测要点：OwnerData=True 时不要手动 Items.Add；OnData 通过 Item.Index 从数据源取值；跳转选中后要保证 TopItem 可见并使用 BeginUpdate/EndUpdate。 工程：`demos/16_VirtualListEx/LCLAdv_16_VirtualList.lpr`。
- **17 SynEdit 代码折叠**：JavaScript 源码演示代码折叠槽的展开/折叠、FoldAll、单行折叠与行号跳转，以及 FoldState 状态显示。 控件：TSynEdit、TSynGutterCodeFolding、TSynJavaScriptSyn、CodeFold 相关 API。实测要点：CodeFoldAction 行号存在 off-by-one 现象，按截图与状态验证实际折叠起始行；折叠槽需配合 TSynGutterCodeFolding。 工程：`demos/17_SynEditFoldEx/LCLAdv_17_SynEditFold.lpr`。
- **18 SynEdit 双栏多高亮器与独立折叠**：左栏 LFM 窗体定义、右栏统一 Diff：同一窗体中两个不同高亮器协同多个独立代码折叠容器。 控件：两个 TSynMemo、TSynLFMSyn、TSynDiffSyn、TSplitter、独立 TSynGutterCodeFolding。实测要点：TSplitter 在 LCL 4.8 没有 Behavior 属性；双 SynMemo 需分别挂高亮器与折叠槽，避免共享折叠状态。 工程：`demos/18_SynEditMultiEx/LCLAdv_18_SynEditMulti.lpr`。
- **19 TreeView 高级自绘：进度条、状态徽章与自定义箭头**：交付计划树：在 cdPostPaint 阶段叠加进度条与四色状态徽章，并用 OnCustomDrawArrow 替换默认展开箭头。 控件：TTreeView（OnAdvancedCustomDrawItem / OnCustomDrawArrow）、TTreeNode.DisplayRect、TStatusBar。实测要点：OnCustomDrawItem 只触发 cdPrePaint，叠加内容应在 OnAdvancedCustomDrawItem 的 cdPostPaint 绘制；方法内局部变量不要命名 Canvas；TTreeView 无 RowHeight；Graphics 无 RGB 函数需自建。 工程：`demos/19_TreeCustomDrawEx/LCLAdv_19_TreeCustomDraw.lpr`。
- **20 TPlotFunctionPanel 事件驱动函数绘图**：三种函数预设（二次函数、正弦叠加、衰减振荡）加 Active 关闭态：OnCalcPlot 按像素采样，坐标轴、刻度、网格与线宽联动。 控件：TPlotFunctionPanel、TPlotXAxis/TPlotYAxis、TTrackBar、TRadioGroup、TCheckBox、TStatusBar。实测要点：来自 `lazplotfunction` 包；`OnCalcPlot(const X: TPlotFloat; out Y: TPlotFloat)` 是采样回调；`XAxis/YAxis` 的 `Origin/Interval/Ticks/TickMode/GridInterval/GridColor/LegendFormat` 控制轴与网格；标题是 `Caption.Title` 对象属性；`Active=False` 只画网格。 工程：`demos/20_PlotFunctionEx/LCLAdv_20_PlotFunction.lpr`。
- **21 TPlotExpressionPanel 表达式解析与参数绘图**：可编辑表达式加 a/b/c 参数框，三种预设与手改表达式实时重绘。 控件：TPlotExpressionPanel、TFPExpressionParser、TEdit、TRadioGroup、TStatusBar。实测要点：`Identifiers.AddFloatVariable` 运行期改参；`fpexprpars` 默认未注册 `sin/cos/exp`，必须用 `Identifiers.AddFunction('sin', 'F', 'F', @cb)` 注册；非法表达式会在绘制阶段抛 `EExprParser` 并弹异常框，UI 应先校验再应用。 工程：`demos/21_PlotExpressionEx/LCLAdv_21_PlotExpression.lpr`。
- **22 AnchorDocking 浮动与布局持久化**：在实验 14 基础上验证 `ManualFloat` 手动浮动属性面板、`SaveLayoutToConfig`/`LoadLayoutFromConfig` 读写 XML 布局、浮动状态保存后重新加载恢复、重新停靠与重置布局。 控件：TAnchorDockPanel、TAnchorDockMaster、TXMLConfigStorage、TButton、TStatusBar。实测要点：`ManualFloat(AControl)` 内部 `GetAnchorSite` 后 `Site.Undock`，浮动站点是 `TAnchorDockHostSite`（TCustomForm）独立顶层窗口；保存需同时调 `SaveLayoutToConfig` 与 `SaveSettingsToConfig`，再 `WriteToDisk`；加载需 `TXMLConfigStorage.Create(File, True)`，调 `LoadLayoutFromConfig(XMLConfig, True)` 与 `LoadSettingsFromConfig`；`OnCreateControl` 需按 Name 返回已有存活窗体；重新停靠用 `ManualDock(GetAnchorSite(Ctl), AnchorDockPanel1, alRight)`；运行时改的浮动窗口 Caption/BorderStyle 不随布局 XML 自动恢复。 工程：`demos/22_AnchorFloatPersistEx/LCLAdv_22_AnchorFloat.lpr`。
- **23 LazReport 报表多带与内嵌预览**：以 `.lrf` 模板（标题/页头/主数据/汇总 4 个 band）绑定运行时 `TBufDataset`，在 `TfrPreview` 内嵌预览，支持 6/8 行刷新、PageWidth/OnePage 缩放与 HTML 导出。 控件：TfrReport、TfrBandView、TfrMemoView、TfrDBDataSet、TfrPreview、TBufDataset、TfrHTMExportFilter。实测要点：本机首次 `TfrReport.Create` 可能在资源初始化处报 OS Code 6，须在 `Application.Initialize` 后预热创建并释放一个实例；`TBufDataset.FieldDefs` 不走 LFM，运行时 `FieldDefs.Add`；`TfrPreview.Zoom` 是百分比；A4 按 794x1123（96dpi）坐标设计。 工程：`demos/23_LazReportEx/LCLAdv_23_LazReport.lpr`。
- **24 TTaskDialog 原生任务对话框**：六个场景集中验证信息确认（展开详情 + 页脚）、警告与验证复选框、自定义命令链接（标题 + CommandLinkHint 说明）、单选任务按钮组、OnTimer 驱动的进度条，以及 SimpleQuery 查询输入。 控件：TTaskDialog、TTaskDialogButtons、TTaskDialogProgressBar、TTaskDialogRadioButtonItem、TTimer、TStatusBar。实测要点：必须给可执行文件嵌入 Common Controls v6 manifest（本工程 `LCLAdv_24_TaskDialog.manifest/.rc/.res` 并在 `.lpr` 用 `{$R ...res}` 引入），否则 `TaskDialogIndirect(nil,...)` 返回非 E_INVALIDARG，LCL 会静默回退到仿真实现；原生模式下命令链接说明由 `CommandLinkHint` 提供，`tfExpandedByDefault` 对应旧文档的 tfExpandByDefault；`SimpleQuery` 会按源码判断强制走仿真对话框；`OnButtonClicked` 事件签名为 `(Sender: TObject; AModalResult: TModalResult; var ACanClose: Boolean)`，`OnTimer` 为 `(Sender: TObject; TickCount: Cardinal; var Reset: Boolean)`；`Execute(Handle)` 传父窗口句柄。 工程：`demos/24_TaskDialogEx/LCLAdv_24_TaskDialog.lpr`。
- **25 TAChart 交互分析工具集：数据点、缩放、图例切换与位图导出**：24 小时 CPU / 内存双曲线，左侧操作面板（全景、定位峰值、隐藏内存、导出 BMP 预览、清除标记），右侧 `TChart` 与底部状态栏；`TChartToolset` 声明 `TDataPointClickTool`、`TDataPointHintTool`、`TZoomDragTool`、`TPanDragTool`。 控件：TChart、TLineSeries、TChartToolset、TDataPointClickTool、TDataPointHintTool、TZoomDragTool、TPanDragTool、TImage、TTimer、TStatusBar。实测要点：数据点点击工具必须显式设置 `Shift = [ssLeft]`，默认空集合不触发 `OnPointClick`；程序化缩放要设置 `Chart1.LogicalExtent := DoubleRect(xmin, ymin, xmax, ymax)`，直接设置 `Axis.Range.Min/Max` 不会裁剪曲线；悬停提示由 `TDataPointHintTool.OnHint` 返回文本，`TZoomDragTool` 用 `Shift=[ssShift, ssLeft]`、`TPanDragTool` 用 `[ssCtrl, ssLeft]`；`TChart.SaveToBitmapFile` 导出位图到 `TImage` 预览；`TLineSeries.Active=False` 可隐藏图例系列。 工程：`demos/25_ChartToolsEx/LCLAdv_25_ChartTools.lpr`。
- **26 TCoolBar 多带工具栏：带内嵌工具条、搜索面板与视图切换**：类下载器主窗，顶部 `TCoolBar` 三个 `TCoolBand` 同排（快捷操作、搜索与筛选、视图），分别承载 `TToolBar`（新建/开始/暂停）、内嵌 `TEdit + TComboBox` 搜索面板与视图工具条；左侧面板控制隐藏搜索带、ShowText、主题/经典外观、抓手样式与宽度、固定带顺序，右侧 `TListView` 实时筛选 7 条模拟任务。 控件：TCoolBar、TCoolBand、TToolBar、TToolButton、TPanel、TEdit、TComboBox、TListView、TSpinEdit、TSplitter、TStatusBar、TImageList、TTimer。实测要点：`TCoolBand.Text` 从 LFM 加载时若 `Canvas` 句柄尚未分配，`DoFontChanged` 直接返回，`FTextWidth/FTextHeight` 保持为 0，视觉上表现为带标题与带内控件重叠、文字贴底裁剪；在 `FormShow` 中先访问 `CoolBar1.Canvas.Handle`，再微调 `Font.Height` 触发 `DoFontChanged`，并重设每个 Band 的 `Text`，即可恢复正确布局；`ShowText=True` 时带内容顺序为抓取条→图标→标题→带内控件，Band 宽度必须给标题和控件同时留足空间，且三带总宽需小于窗体客户宽否则自动换行；`Band.Visible=False` 会隐藏对应带并自动重排其余带；`ShowText=False` 会同时隐藏带首图标；`GrabStyle/GrabWidth/Themed/FixedOrder` 均可运行期切换。 工程：`demos/26_CoolBarEx/LCLAdv_26_CoolBar.lpr`。

- **27 TLvlGraphControl 自动布局依赖图：节点/边样式、选中高亮与关键路径**：以“LCL-UI-Lab 发布流水线”为例，13 个节点 / 19 条边构成无环 DAG，右侧 `TLvlGraphControl` 自动分层排布并循环展示需求、选型、知识库、设计、编码、构建、实跑、截图、文档、发布与归档；左侧控制台可重新加载、重新布局、高亮关键路径（10 条边）、切换矩形/椭圆/无节点、曲线/直线边、悬停高亮与 `lgoReduceBackEdges`，底部状态栏与单选日志实时反馈。 控件：TLvlGraphControl、TLvlGraph、TLvlGraphNode、TLvlGraphEdge、TLvlGraphNodeStyle、TLvlGraphEdgeStyle、TLvlGraphCtrlOptions、TComboBox、TCheckBox、TButton、TMemo、TSplitter、TStatusBar、TTimer。实测要点：`TLvlGraphControl` 位于 LazControls 的 `LvlGraphCtrl` 单元，需在工程引用 `LazControls`；节点与边通过 `Graph.GetNode/GetEdge` 创建，节点用 `MakeFPColor` 手工上色并设 `NodeStyle.Coloring=lgncNone`；`NodeStyle.Shape` 支持 `lgnsRectangle/lgnsEllipse/lgnsNone`，`EdgeStyle.Shape` 支持 `lgesCurved/lgesStraight`；`Options` 的 `lgoAutoLayout/lgoStraightenGraph/lgoMouseSelects/lgoHighlightNodeUnderMouse/lgoHighlightEdgeNearMouse/lgoReduceBackEdges` 可运行期切换；节点高度按 `Max(InWeight,OutWeight)` 缩放，统一 `Edge.Weight=1.0` 可得到稳定高度；`CreateTopologicalLevels` 对含环图用 DFS 跳过回边会导致层级错乱（回边目标可能落到最左层），应喂无环 DAG，`lgoReduceBackEdges` 只能降低已有回边的节点层级；`UpdateScrollBars` 始终调用 `ShowScrollBar(..., True)`，滚动条会常显；在 LFM 给 `TComboBox` 写 `Text` 且保持默认 `csDropDown` 会在 `CreateWnd` 触发 `OS Code 6: 句柄无效`，改用 `Style=csDropDownList` + `ItemIndex=0` 并去掉 `Text` 即可。 工程：`demos/27_LvlGraphEx/LCLAdv_27_LvlGraph.lpr`。

- **28 工具流工作台：自绘画布 + 工具面板拖放 + 参数检查器 + 运行监视**：以“内容生产自动化”7 节点 / 8 连线工作流为例，左侧自绘工具面板（13 个工具、搜索过滤、拖放或双击添加），中间 `TPaintBox` 自绘画布（世界坐标 + 平移/缩放、点阵网格、圆角节点卡、贝塞尔连线、状态与进度联动、端口拖线、框选/多选/吸附、小地图跳转），右侧 `TValueListEditor` 参数检查器 + `TListView` 执行列表 + `TMemo` 日志，顶部运行/暂停/停止/撤销/重做工具栏。 控件：TPaintBox、TPanel、TListBox（lbOwnerDrawFixed + OnDrawItem）、TValueListEditor、TListView、TProgressBar、TMemo、TEdit、TSplitter、TStatusBar、TButton、TTimer。实测要点：`TPaintBox` 只负责绘制，拖放热区要挂在覆盖整个客户区的宿主 `TPanel` 上并在 `OnDragOver/OnDragDrop` 里做屏幕→世界坐标换算并 `Accept=True`；`TValueListEditor` 适合作为动态属性检查器，用 `Strings.Values[key]` 建行、`ItemProps[key].ReadOnly/EditStyle` 控编辑方式、`OnGetPickList` 提供候选、`OnValidate` 拦非法值并回写规范值；`TListBox` owner-draw 必须 `Style=lbOwnerDrawFixed` + 固定 `ItemHeight`，`AddObject` 存索引要存 `idx+1`（0 会被当作 nil）；`TPaintBox.OnPaint` 先画到 `TBitmap` 再一次性 `Draw` 可消除拖动/缩放闪烁；滚轮缩放用 `OnMouseWheelUp/Down` 并置 `Handled=True`，光标位置通过 `Mouse.CursorPos` + `ScreenToClient` 换算；节点运行顺序用 Kahn 拓扑排序，撤销/重做存快照栈。 工程：`demos/28_ToolFlowCanvasEx/LCLAdv_28_ToolFlow.lpr`。


- **29 命令面板与通知中心：Ctrl+K 模糊搜索、自绘候选列表与通知队列**：以工具流桌面软件“命令面板 + 通知中心”为主题，顶部深色页头 + 工具栏（打开命令面板 / 通知队列演示 / 分类筛选 / 重置工作区），左侧工作台概览（今日执行 / 可用命令 / 最近命令）、最近执行列表与三个快捷操作，中区 4 列命令速查表（29 条命令 / 6 大分类，支持分类筛选与双击执行），Ctrl+K 居中唤出 700×470 命令面板（搜索框、命中计数、自绘候选：分类色条 / 标题 / 分类+说明 / 快捷键、键盘上下选择 / Enter 执行 / Esc 关闭），右上角通知卡（色条 + 标题 + 消息 + 倒计时进度条，队列依次展示）。 控件：TPanel、TListView、TListBox（lbOwnerDrawFixed + OnDrawItem）、TEdit（TextHint + OnKeyDown）、TComboBox、TProgressBar、TStatusBar、TTimer、TButton、TLabel。实测要点：`{$R *.lfm}` 必须写在 `implementation` 之前，漏掉时编译照样通过但窗体资源不链接，运行时得到空窗体且无异常；`TPanel` 没有 `Layout` 属性（LFM 会报 Unknown property）；`TStatusBar` 默认 `SimplePanel=True`，必须显式 `SimplePanel=False` 才能显示 `Panels[].Text`，且 StatusBar 要排在 Align=alClient 的主面板之前；命令面板用 `TPanel + TEdit + 自绘 TListBox` 组合，`ItemHeight=46` 固定行高，选中/上下移动后 `Invalidate` 重绘；`TEdit.TextHint` 在获得焦点时会被隐藏，截图空查询态时把焦点交给列表；候选评分覆盖标题/分类/快捷键/说明/关键词并支持中文子序列匹配，空查询按最近命令置顶；通知队列用 TStringList 存 `标题#1消息#1颜色#1自动隐藏`，`TTimer` 递减进度条并在归零后出队下一条。 工程：`demos/29_CommandPaletteEx/LCLAdv_29_CommandPalette.lpr`。


- **30 流程大纲与状态编辑器：TreeView 多选 / 就地重命名 / 状态图标 + OwnerDraw 状态下拉**：以发布流水线为主题，深色页头 + 工具栏（重命名 F2 / 切换状态 / 标记完成 / 展开全部 / 折叠全部 / 重置）+ 4 个指标卡（任务 11 / 运行中 2 / 阻塞 2 / 已完成 1）；左侧 `TreeOutline` 含 16 个节点（根 + 4 阶段 + 11 任务），通过 `OnCreateNodeClass` 使用自定义 `TOutlineNode`（OwnerName / Status / Progress），`StateImages` 四色状态圆点、Ctrl/Shift 多选、`RowSelect` 整行高亮、`OnEditing/OnEdited` 就地重命名；右侧节点检查器显示选中名称与多选提示、OwnerDraw 固定 46px 行高的状态下拉（色点 + 状态名 + 说明双行）、进度条与百分比、负责人编辑框、四状态图例和可换行日志；阶段与根节点状态按子任务汇总（阻塞优先，其次已完成，再运行中）并计算平均进度，多选批量改状态后自动刷新指标卡。 控件：TTreeView（OnCreateNodeClass / OnEditing / OnEdited / OnEditingEnd / OnSelectionChanged / OnKeyDown）、TComboBox（csOwnerDrawFixed + OnDrawItem + OnMeasureItem）、TProgressBar、TPanel、TEdit、TMemo、TStatusBar、TImageList、TTimer、TButton、TLabel、TShape。实测要点：`TTreeView` 与 `TComboBox` 在 LCL 4.8 未发布 `DoubleBuffered`，写进 LFM 会抛 `EReadError: Unknown property "DoubleBuffered"`；`TTreeNode.EditText` 的返回值是调用前是否已经在编辑，不是本次是否成功，应改用 `TreeOutline.IsEditing` 判断；`TProgressBar` 无 `BarColor` 属性；`DrawText` 在 LCL/FPC 不可用，改 `Canvas.TextRect`；`TreeOutline.ScrollBars=ssVertical` 可去掉多余横向滚动条；`MemoLog.WordWrap=True` 避免日志被裁；多选遍历用 `Node.Selected or Node.MultiSelected`，根/阶段只读汇总，任务可编辑；`OnEdited` 的 `var S` 可做 Trim、长度限制和空值回退。 工程：`demos/30_WorkflowOutlineEx/LCLAdv_30_WorkflowOutline.lpr`。

## 构建与验证

- Windows x64 + Lazarus 4.8 / FPC 3.2.2：`pmmake pmmake.pms --dry-run` 输出 `projects=30 dproj=0 lpi=30 failed=0 warnings=0`，退出码 0。
- `pmmake pmmake.pms --build --mode=Release --rebuild` 输出 `builds=30 buildfailed=0`，退出码 0。
- UI 合规：30 个实验均提供真实 `.lfm` 并与其 `.pas` 成对，无纯代码堆标准控件的工程。
- 截图：122 张 JPG 均为真实运行窗口，全部逐张目检；实验 07 的示例目录改为按可执行文件相对路径定位。
- DPI / 字体：已按 PM_V2 与 ClearType 统一修正工程，并完成 96 DPI 抽样编译实跑与 125%/150% 布局缩放探针（见 `docs/validation/20261228-lcl-font-dpi-fix/`）；实测 125% 布局适配 1080p，150% 字体仍清晰但 1280x800 固定大窗体受缩放后最小约束影响会超过 1080p 工作区，需滚动/自适应；物理高 DPI 显示器与多显示器回归仍待复验。Linux / macOS / Delphi 未验证，详见 `docs/PLATFORM_COMPATIBILITY.md`。

## 许可证

MIT，详见 [`LICENSE`](LICENSE)。第三方 LCL 组件说明见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

## 项目依赖关系

- 构建工具：Lazarus 4.8（含 FPC 3.2.2）与 PascalMake（`pmmake`，仓库地址 https://github.com/PassByYou888/Z-PasMake ）。
- 依赖包：LCL、LazReport、SynEdit、LazControls、AnchorDocking、DateTimeCtrls、TAChart、laz.virtualtreeview_package、lazplotfunction，均为 Lazarus 发行版自带组件包，仓库不重复打包。
- 运行环境：Windows x64 桌面；Linux/macOS 与 Delphi 未验证，详见 `docs/PLATFORM_COMPATIBILITY.md`。
- 许可与第三方说明：MIT（`LICENSE`）；第三方组件见 `THIRD_PARTY_NOTICES.md`。

## 技术体系构成

- 语言与框架：Object Pascal（`{$mode objfpc}`）、Lazarus 4.8 LCL、FPC 3.2.2。
- 组织形式：30 个独立 `.lfm + .pas` 实验工程，统一由 `pmmake.pms` 生成 `.lpi` 并驱动构建。
- 覆盖主题：树/列表/表格、输入与布局、虚拟树与虚拟列表、图表、文件与过滤、SynEdit 高亮/搜索/书签/折叠、菜单动作、自绘、停靠、拖放、函数绘图与表达式解析、TCoolBar 多带工具栏与带内嵌控件、TLvlGraphControl 自动布局依赖图、命令面板与通知中心、跨阶段任务大纲树与 OwnerDraw 状态下拉。
- 实验记录：`docs/EXPERIMENTS.md`、`docs/UI_DESIGN.md`、`docs/PLATFORM_COMPATIBILITY.md`。

## 代码量统计

- 源码与工程文件：36 个 `.pas`、30 个 `.lpr`、36 个 `.lfm`、30 个 `.lpi`、1 个 `.pms`，另有实验 24 的 `.manifest`、`.rc`、`.res` 清单资源。
- 行数：Pascal 代码（`.pas` + `.lpr`）约 14700 行，`.lfm` 设计文件约 7700 行，全部受控文本约 2.2 万行。
- 截图：122 张真实运行窗口 JPG（`docs/screenshots/`）。

## AI 重生成成本假设估算

- 假设性估算：若由 AI 从零重写同等规模实验工程与文档，按约 2.2 万行级文本与 122 张截图复核计，属于中等规模；实际 token 消耗取决于模型与迭代次数。
- 以上为假设性估算，不代表实际发生费用，代码也不一定全部由 AI 生成；仓库不提供费用承诺。

## Demo 截图

以下 122 张截图均由本仓库实验程序实际运行产生，按实验分组排列，每张图上方一行说明其用途。

### 实验 01：TreeView / ListView / ToolBar / Splitter

工程：`demos/01_TreeListEx/LCLAdv_01_TreeList.lpr`，启动 `bin/LCLAdv_01_TreeList.exe`。

初始状态：分类树、资源列表、工具栏与状态栏（`01_TreeListEx`）。

![初始状态：分类树、资源列表、工具栏与状态栏](docs/screenshots/01_TreeList_1.jpg)

选中“UI 控件”分类并勾选两行记录（`01_TreeListEx`）。

![选中“UI 控件”分类并勾选两行记录](docs/screenshots/01_TreeList_2.jpg)

选中“网络”分类并按状态降序排序（`01_TreeListEx`）。

![选中“网络”分类并按状态降序排序](docs/screenshots/01_TreeList_3.jpg)

### 实验 02：StringGrid 自绘 / ValueListEditor / HeaderControl

工程：`demos/02_GridsEx/LCLAdv_02_Grids.lpr`，启动 `bin/LCLAdv_02_Grids.exe`。

初始界面：60% 阈值、自绘进度条与配置值列表（`02_GridsEx`）。

![初始界面：60% 阈值、自绘进度条与配置值列表](docs/screenshots/02_Grids_1.jpg)

阈值调到 85% 并选中“代码生成”行（`02_GridsEx`）。

![阈值调到 85% 并选中“代码生成”行](docs/screenshots/02_Grids_2.jpg)

主题改为森林绿、模式改为专家并完成代码生成（`02_GridsEx`）。

![主题改为森林绿、模式改为专家并完成代码生成](docs/screenshots/02_Grids_3.jpg)

### 实验 03：数字 / 日期 / 颜色 / 选项组控件

工程：`demos/03_InputsEx/LCLAdv_03_Inputs.lpr`，启动 `bin/LCLAdv_03_Inputs.exe`。

初始界面：数值、日期、颜色与选项组默认值（`03_InputsEx`）。

![初始界面：数值、日期、颜色与选项组默认值](docs/screenshots/03_Inputs_1.jpg)

状态 2：数量 7、金额 80、评分 66.50、日期 2027-03-08、专家模式（`03_InputsEx`）。

![状态 2：数量 7、金额 80、评分 66.50、日期 2027-03-08、专家模式](docs/screenshots/03_Inputs_2.jpg)

状态 3：数量 3、金额 40、评分 3.25、日期 2026-06-15、调试模式（`03_InputsEx`）。

![状态 3：数量 3、金额 40、评分 3.25、日期 2026-06-15、调试模式](docs/screenshots/03_Inputs_3.jpg)

### 实验 04：PageControl / FlowPanel / TabControl + Notebook / ScrollBox + Splitter

工程：`demos/04_LayoutEx/LCLAdv_04_Layout.lpr`，启动 `bin/LCLAdv_04_Layout.exe`。

PageControl 第 1 页、FlowPanel 自动换行与分割标题（`04_LayoutEx`）。

![PageControl 第 1 页、FlowPanel 自动换行与分割标题](docs/screenshots/04_Layout_1.jpg)

第 2 页：TabControl 与 Notebook 同步到“参数”（`04_LayoutEx`）。

![第 2 页：TabControl 与 Notebook 同步到“参数”](docs/screenshots/04_Layout_2.jpg)

第 3 页：ScrollBox 缩小滚动并保留右侧分隔面板（`04_LayoutEx`）。

![第 3 页：ScrollBox 缩小滚动并保留右侧分隔面板](docs/screenshots/04_Layout_3.jpg)

### 实验 05：VirtualTreeView 多列树与复选框

工程：`demos/05_VSTEx/LCLAdv_05_VST.lpr`，启动 `bin/LCLAdv_05_VST.exe`。

初始界面：四组节点各展开三个子节点（`05_VSTEx`）。

![初始界面：四组节点各展开三个子节点](docs/screenshots/05_VST_1.jpg)

勾选 3 项任务并将焦点移到“UI 控件实验”（`05_VSTEx`）。

![勾选 3 项任务并将焦点移到“UI 控件实验”](docs/screenshots/05_VST_2.jpg)

全部 16 个节点均被勾选（`05_VSTEx`）。

![全部 16 个节点均被勾选](docs/screenshots/05_VST_3.jpg)

### 实验 06：TAChart 组合图、饼图与数值标签

工程：`demos/06_ChartEx/LCLAdv_06_Chart.lpr`，启动 `bin/LCLAdv_06_Chart.exe`。

柱状图与折线图组合的季度趋势（`06_ChartEx`）。

![柱状图与折线图组合的季度趋势](docs/screenshots/06_Chart_1.jpg)

饼图展示渠道占比并带百分比标签（`06_ChartEx`）。

![饼图展示渠道占比并带百分比标签](docs/screenshots/06_Chart_2.jpg)

仅柱状图并显示数值标签（`06_ChartEx`）。

![仅柱状图并显示数值标签](docs/screenshots/06_Chart_3.jpg)

### 实验 07：文件浏览与实时过滤控件

工程：`demos/07_FileFilterEx/LCLAdv_07_FileFilter.lpr`，启动 `bin/LCLAdv_07_FileFilter.exe`。

文件与 Shell 页：目录树、文件清单、掩码与手动列表（`07_FileFilterEx`）。

![文件与 Shell 页：目录树、文件清单、掩码与手动列表](docs/screenshots/07_FileFilter_1.jpg)

LazControls 实时过滤页：Grid / 图表 / LCL（`07_FileFilterEx`）。

![LazControls 实时过滤页：Grid / 图表 / LCL](docs/screenshots/07_FileFilter_2.jpg)

实时过滤页另一组条件：控件 / 过滤 / Laz（`07_FileFilterEx`）。

![实时过滤页另一组条件：控件 / 过滤 / Laz](docs/screenshots/07_FileFilter_3.jpg)

### 实验 08：基础输入与显示控件全景

工程：`demos/08_BasicsEx/LCLAdv_08_Basics.lpr`，启动 `bin/LCLAdv_08_Basics.exe`。

第 1 页初始状态：文本、掩码、下拉与读数区（`08_BasicsEx`）。

![第 1 页初始状态：文本、掩码、下拉与读数区](docs/screenshots/08_Basics_1.jpg)

全部输入控件改为状态 2 数值后刷新读数（`08_BasicsEx`）。

![全部输入控件改为状态 2 数值后刷新读数](docs/screenshots/08_Basics_2.jpg)

第 2 页：Canvas 图形绘制与图像预览（`08_BasicsEx`）。

![第 2 页：Canvas 图形绘制与图像预览](docs/screenshots/08_Basics_3.jpg)

### 实验 09：SynEdit 语法高亮与只读面板

工程：`demos/09_SynEditEx/LCLAdv_09_SynEdit.lpr`，启动 `bin/LCLAdv_09_SynEdit.exe`。

初始状态：Python 高亮与右侧只读 XML（`09_SynEditEx`）。

![初始状态：Python 高亮与右侧只读 XML](docs/screenshots/09_SynEdit_1.jpg)

追加注释后行数与字符统计刷新（`09_SynEditEx`）。

![追加注释后行数与字符统计刷新](docs/screenshots/09_SynEdit_2.jpg)

XML 只读面板获得焦点（`09_SynEditEx`）。

![XML 只读面板获得焦点](docs/screenshots/09_SynEdit_3.jpg)

### 实验 10：菜单、动作列表与状态联动

工程：`demos/10_MenuActionsEx/LCLAdv_10_MenuActions.lpr`，启动 `bin/LCLAdv_10_MenuActions.exe`。

状态 1：主菜单、工具条、文档区与日志面板（`10_MenuActionsEx`）。

![状态 1：主菜单、工具条、文档区与日志面板](docs/screenshots/10_MenuActions_1.jpg)

执行“新建”动作后的文档与历史记录（`10_MenuActionsEx`）。

![执行“新建”动作后的文档与历史记录](docs/screenshots/10_MenuActions_2.jpg)

执行“显示日志”动作并切换状态（`10_MenuActionsEx`）。

![执行“显示日志”动作并切换状态](docs/screenshots/10_MenuActions_3.jpg)

### 实验 11：ListView 多视图与 TreeView 目录

工程：`demos/11_ListViewTreeEx/LCLAdv_11_ListViewTree.lpr`，启动 `bin/LCLAdv_11_ListViewTree.exe`。

状态 1：文档目录的报表视图（`11_ListViewTreeEx`）。

![状态 1：文档目录的报表视图](docs/screenshots/11_ListViewTree_1.jpg)

状态 2：数据目录带复选框的多选列表（`11_ListViewTreeEx`）。

![状态 2：数据目录带复选框的多选列表](docs/screenshots/11_ListViewTree_2.jpg)

状态 3：图像目录的大图标视图（`11_ListViewTreeEx`）。

![状态 3：图像目录的大图标视图](docs/screenshots/11_ListViewTree_3.jpg)

### 实验 12：SynEdit 搜索、书签与只读装饰

工程：`demos/12_SynEditAdvEx/LCLAdv_12_SynEditAdv.lpr`，启动 `bin/LCLAdv_12_SynEditAdv.exe`。

初始：12 行 Python 代码与行号栏（`12_SynEditAdvEx`）。

![初始：12 行 Python 代码与行号栏](docs/screenshots/12_SynEditAdv_1.jpg)

搜索 sample 并选中第 1 处匹配（`12_SynEditAdvEx`）。

![搜索 sample 并选中第 1 处匹配](docs/screenshots/12_SynEditAdv_2.jpg)

书签跳转与高亮状态（`12_SynEditAdvEx`）。

![书签跳转与高亮状态](docs/screenshots/12_SynEditAdv_3.jpg)

### 实验 13：ListBox / ListView 自绘任务面板

工程：`demos/13_CustomDrawEx/LCLAdv_13_CustomDraw.lpr`，启动 `bin/LCLAdv_13_CustomDraw.exe`。

状态 1：自绘任务列表与指标卡（`13_CustomDrawEx`）。

![状态 1：自绘任务列表与指标卡](docs/screenshots/13_CustomDraw_1.jpg)

状态 2：切换任务选中并更新指标（`13_CustomDrawEx`）。

![状态 2：切换任务选中并更新指标](docs/screenshots/13_CustomDraw_2.jpg)

状态 3：筛选并刷新列表（`13_CustomDrawEx`）。

![状态 3：筛选并刷新列表](docs/screenshots/13_CustomDraw_3.jpg)

### 实验 14：AnchorDocking 多面板停靠工作区

工程：`demos/14_AnchorDockEx/LCLAdv_14_AnchorDock.lpr`，启动 `bin/LCLAdv_14_AnchorDock.exe`。

状态 1：目录树、属性与编辑器三栏停靠（`14_AnchorDockEx`）。

![状态 1：目录树、属性与编辑器三栏停靠](docs/screenshots/14_AnchorDock_1.jpg)

状态 2：属性面板获得焦点并高亮数量行（`14_AnchorDockEx`）。

![状态 2：属性面板获得焦点并高亮数量行](docs/screenshots/14_AnchorDock_2.jpg)

状态 3：代码编辑区激活，状态栏显示当前面板（`14_AnchorDockEx`）。

![状态 3：代码编辑区激活，状态栏显示当前面板](docs/screenshots/14_AnchorDock_3.jpg)

### 实验 15：ListBox / TreeView 拖放重排与真实鼠标拖放

工程：`demos/15_DragDropEx/LCLAdv_15_DragDrop.lpr`，启动 `bin/LCLAdv_15_DragDrop.exe`。

状态 1：三类拖放实验初始界面（`15_DragDropEx`）。

![状态 1：三类拖放实验初始界面](docs/screenshots/15_DragDrop_1.jpg)

状态 2：任务程序化重排并移入已完成（`15_DragDropEx`）。

![状态 2：任务程序化重排并移入已完成](docs/screenshots/15_DragDrop_2.jpg)

状态 3：测试组节点改挂到研发组下（`15_DragDropEx`）。

![状态 3：测试组节点改挂到研发组下](docs/screenshots/15_DragDrop_3.jpg)

真实鼠标拖放：三类拖放全部成功（`15_DragDropEx`）。

![真实鼠标拖放：三类拖放全部成功](docs/screenshots/15_DragDrop_4_real.jpg)

真实鼠标拖放后日志滚回顶部（`15_DragDropEx`）。

![真实鼠标拖放后日志滚回顶部](docs/screenshots/15_DragDrop_5_real_logtop.jpg)

### 实验 16：TListView 虚拟列表 5 万条

工程：`demos/16_VirtualListEx/LCLAdv_16_VirtualList.lpr`，启动 `bin/LCLAdv_16_VirtualList.exe`。

状态 1：初始 50000 条虚拟列表（`16_VirtualListEx`）。

![状态 1：初始 50000 条虚拟列表](docs/screenshots/16_VirtualList_1.jpg)

状态 2：仅看警告 6250 条，选中序号 24（`16_VirtualListEx`）。

![状态 2：仅看警告 6250 条，选中序号 24](docs/screenshots/16_VirtualList_2.jpg)

状态 3：跳转序号 40000 并选中（`16_VirtualListEx`）。

![状态 3：跳转序号 40000 并选中](docs/screenshots/16_VirtualList_3.jpg)

状态 4：倒序浏览首行 050000（`16_VirtualListEx`）。

![状态 4：倒序浏览首行 050000](docs/screenshots/16_VirtualList_4.jpg)

### 实验 17：SynEdit 代码折叠

工程：`demos/17_SynEditFoldEx/LCLAdv_17_SynEditFold.lpr`，启动 `bin/LCLAdv_17_SynEditFold.exe`。

状态 1：全部展开，JS 折叠槽显示 [-] （`17_SynEditFoldEx`）。

![状态 1：全部展开，JS 折叠槽显示 [-] ](docs/screenshots/17_SynEditFold_1.jpg)

状态 2：FoldAll(0) 全部折叠，FoldState 13（`17_SynEditFoldEx`）。

![状态 2：FoldAll(0) 全部折叠，FoldState 13](docs/screenshots/17_SynEditFold_2.jpg)

状态 3：折叠第 4 行 loadConfig，行号 4→15（`17_SynEditFoldEx`）。

![状态 3：折叠第 4 行 loadConfig，行号 4→15](docs/screenshots/17_SynEditFold_3.jpg)

状态 4：折叠第 17 行 for 块，行号 17→24（`17_SynEditFoldEx`）。

![状态 4：折叠第 17 行 for 块，行号 17→24](docs/screenshots/17_SynEditFold_4.jpg)

### 实验 18：SynEdit 双栏多高亮器与独立折叠

工程：`demos/18_SynEditMultiEx/LCLAdv_18_SynEditMulti.lpr`，启动 `bin/LCLAdv_18_SynEditMulti.exe`。

状态 1：LFM 与 Diff 双栏全展开，折叠槽可见（`18_SynEditMultiEx`）。

![状态 1：LFM 与 Diff 双栏全展开，折叠槽可见](docs/screenshots/18_SynEditMulti_1.jpg)

状态 2：LFM 第 7 行 PanelTop 折叠，隐藏 8-20 行（`18_SynEditMultiEx`）。

![状态 2：LFM 第 7 行 PanelTop 折叠，隐藏 8-20 行](docs/screenshots/18_SynEditMulti_2.jpg)

状态 3：Diff 第 5 行 hunk 折叠，隐藏 6-16 行（`18_SynEditMultiEx`）。

![状态 3：Diff 第 5 行 hunk 折叠，隐藏 6-16 行](docs/screenshots/18_SynEditMulti_3.jpg)

状态 4：LFM 内层第 13 行与 Diff 第 3 行同时折叠（`18_SynEditMultiEx`）。

![状态 4：LFM 内层第 13 行与 Diff 第 3 行同时折叠](docs/screenshots/18_SynEditMulti_4.jpg)

### 实验 19：TreeView 高级自绘：进度条、状态徽章与自定义箭头

工程：`demos/19_TreeCustomDrawEx/LCLAdv_19_TreeCustomDraw.lpr`，启动 `bin/LCLAdv_19_TreeCustomDraw.exe`。

状态 1：初始交付计划树，总进度 49%、13 个节点（`19_TreeCustomDrawEx`）。

![状态 1：初始交付计划树，总进度 49%、13 个节点](docs/screenshots/19_TreeCustomDraw_1.jpg)

状态 2：推进一轮，根节点 73%、架构设计 100%（`19_TreeCustomDrawEx`）。

![状态 2：推进一轮，根节点 73%、架构设计 100%](docs/screenshots/19_TreeCustomDraw_2.jpg)

状态 3：全部任务完成 100%，满进度条与绿色徽章（`19_TreeCustomDrawEx`）。

![状态 3：全部任务完成 100%，满进度条与绿色徽章](docs/screenshots/19_TreeCustomDraw_3.jpg)

### 实验 20：TPlotFunctionPanel 事件驱动函数绘图

工程：`demos/20_PlotFunctionEx/LCLAdv_20_PlotFunction.lpr`，启动 `bin/LCLAdv_20_PlotFunction.exe`。

状态 1：二次函数 y=0.18x²-2.4x+1，完整网格与坐标轴（`20_PlotFunctionEx`）。

![状态 1：二次函数 y=0.18x²-2.4x+1，完整网格与坐标轴](docs/screenshots/20_PlotFunction_1.jpg)

状态 2：正弦叠加，线宽 4，X [0,12] Y [-6,6]（`20_PlotFunctionEx`）。

![状态 2：正弦叠加，线宽 4，X [0,12] Y [-6,6]](docs/screenshots/20_PlotFunction_2.jpg)

状态 3：衰减振荡，X [0,24]，阻尼曲线（`20_PlotFunctionEx`）。

![状态 3：衰减振荡，X [0,24]，阻尼曲线](docs/screenshots/20_PlotFunction_3.jpg)

状态 4：Active=False，仅绘制坐标轴与网格（`20_PlotFunctionEx`）。

![状态 4：Active=False，仅绘制坐标轴与网格](docs/screenshots/20_PlotFunction_4.jpg)

### 实验 21：TPlotExpressionPanel 表达式解析与参数绘图

工程：`demos/21_PlotExpressionEx/LCLAdv_21_PlotExpression.lpr`，启动 `bin/LCLAdv_21_PlotExpression.exe`。

状态 1：表达式二次函数，a=0.18 b=-2.4 c=1（`21_PlotExpressionEx`）。

![状态 1：表达式二次函数，a=0.18 b=-2.4 c=1](docs/screenshots/21_PlotExpression_1.jpg)

状态 2：sin/cos 组合，a=4.2 b=1.0 c=1.6（`21_PlotExpressionEx`）。

![状态 2：sin/cos 组合，a=4.2 b=1.0 c=1.6](docs/screenshots/21_PlotExpression_2.jpg)

状态 3：exp 衰减振荡，a=8 b=0.12 c=1.45（`21_PlotExpressionEx`）。

![状态 3：exp 衰减振荡，a=8 b=0.12 c=1.45](docs/screenshots/21_PlotExpression_3.jpg)

状态 4：手改表达式 a*x*x/10 - b*sin(c*x)（`21_PlotExpressionEx`）。

![状态 4：手改表达式 a*x*x/10 - b*sin(c*x)](docs/screenshots/21_PlotExpression_4.jpg)

### 实验 22：AnchorDocking 浮动与布局持久化

工程：`demos/22_AnchorFloatPersistEx/LCLAdv_22_AnchorFloat.lpr`，启动 `bin/LCLAdv_22_AnchorFloat.exe`。

状态 1：默认三栏停靠布局（项目目录 / 代码编辑区 / 属性面板），并缓存默认布局 XML（`22_AnchorFloatPersistEx`）。

![状态 1：默认三栏停靠布局](docs/screenshots/22_AnchorFloat_1.jpg)

状态 2：调用 `ManualFloat(ProjectProps)` 后属性面板弹出为独立浮动窗口；主窗体只剩两栏（`22_AnchorFloatPersistEx`）。

![状态 2：属性面板已 ManualFloat 浮动](docs/screenshots/22_AnchorFloat_2.jpg)

状态 2 的浮动属性面板窗口（标题栏为运行时设置的“浮动属性面板（ManualFloat）”，`22_AnchorFloatPersistEx`）。

![状态 2 浮动属性面板窗口](docs/screenshots/22_AnchorFloat_2_float.jpg)

状态 3：浮动布局通过 `SaveLayoutToConfig`/`SaveSettingsToConfig` 写入 `lcl_lab22_layout.xml`（`22_AnchorFloatPersistEx`）。

![状态 3：浮动布局已保存到 XML](docs/screenshots/22_AnchorFloat_3.jpg)

状态 3 对应的浮动属性面板窗口（`22_AnchorFloatPersistEx`）。

![状态 3 浮动属性面板窗口](docs/screenshots/22_AnchorFloat_3_float.jpg)

状态 4：重新停靠后再从 XML 加载布局，属性面板恢复为浮动（IsFloating=True，`22_AnchorFloatPersistEx`）。

![状态 4：从 XML 加载布局并恢复浮动](docs/screenshots/22_AnchorFloat_4.jpg)

状态 4 恢复后的浮动属性面板窗口（标题恢复为控件 Caption“属性面板”，`22_AnchorFloatPersistEx`）。

![状态 4 恢复后的浮动属性面板窗口](docs/screenshots/22_AnchorFloat_4_float.jpg)

### 实验 23：LazReport 报表与内嵌预览

工程：`demos/23_LazReportEx/LCLAdv_23_LazReport.lpr`，启动 `bin/LCLAdv_23_LazReport.exe`；报表模板 `demos/23_LazReportEx/report23.lrf`（程序优先读 exe 同目录，其次回退到 `..\demos\23_LazReportEx\`）。

状态 1：加载 6 行示例数据并生成内嵌预览，标题带、表头带、数据带与汇总带完整显示（`23_LazReportEx`）。

![状态 1：LazReport 内嵌预览 6 行](docs/screenshots/23_LazReport_1.jpg)

状态 2：刷新为 8 行数据后重新生成，使用 `PageWidth` 适合宽度（`23_LazReportEx`）。

![状态 2：刷新 8 行并 PageWidth 适合宽度](docs/screenshots/23_LazReport_2.jpg)

状态 3：`ExportTo` 导出 HTML 到临时目录，状态栏显示输出路径（`23_LazReportEx`）。

![状态 3：导出 HTML](docs/screenshots/23_LazReport_3.jpg)

状态 4：`OnePage` 单页适配，整张报表完整可见（`23_LazReportEx`）。

![状态 4：OnePage 整页适配](docs/screenshots/23_LazReport_4.jpg)

### 实验 24：TTaskDialog 原生任务对话框

工程：`demos/24_TaskDialogEx/LCLAdv_24_TaskDialog.lpr`，启动 `bin/LCLAdv_24_TaskDialog.exe`；清单资源 `LCLAdv_24_TaskDialog.manifest/.rc/.res` 随工程提交，使原生 `TaskDialogIndirect` 可用。

状态 1：原生信息确认，`Title` 主指令、`Text` 正文、`ExpandedText` 详情与 `FooterText` 页脚全部显示（`24_TaskDialogEx`，`--state=1`）。

![状态 1：原生 TTaskDialog 信息确认与展开详情](docs/screenshots/24_TaskDialog_1.jpg)

状态 2：警告图标、Yes/No/Cancel 按钮组、默认 No 与验证复选框（`--state=2`）。

![状态 2：警告与验证复选框](docs/screenshots/24_TaskDialog_2.jpg)

状态 3：自定义命令链接，标题下方的第二行说明来自 `CommandLinkHint`（`--state=3`）。

![状态 3：自定义命令链接与说明](docs/screenshots/24_TaskDialog_3.jpg)

状态 4：单选任务按钮组，默认选中第一项，验证复选框预勾选（`--state=4`）。

![状态 4：单选任务按钮组](docs/screenshots/24_TaskDialog_4.jpg)

状态 5：`tfShowProgressBar + tfCallbackTimer` 的进度条由 `OnTimer` 回调推进（`--state=5`）。

![状态 5：OnTimer 回调驱动进度条](docs/screenshots/24_TaskDialog_5.jpg)

状态 6：`SimpleQuery` 强制走 LCL 仿真任务对话框，展示查询输入框（`--state=6`）。

![状态 6：SimpleQuery 查询输入](docs/screenshots/24_TaskDialog_6.jpg)

主窗口：六个任务对话框场景入口、运行日志与状态栏（无参数启动）。

![主窗口：六个任务对话框场景与运行日志](docs/screenshots/24_TaskDialog_7.jpg)


### 实验 25：TAChart 交互工具集 / 视口缩放 / 位图导出

工程：`demos/25_ChartToolsEx/LCLAdv_25_ChartTools.lpr`，启动 `bin/LCLAdv_25_ChartTools.exe`。

状态 1：24 小时 CPU / 内存全景图，`TChartToolset` 与双曲线系列就绪（`25_ChartToolsEx`，`--state=1`）。

![状态 1：TAChart 全景监控视图](docs/screenshots/25_ChartTools_1.jpg)

状态 2：定位 CPU 峰值，`Chart1.LogicalExtent` 视口缩放到 11..19 小时、45..95%，并用红色菱形标出第 15 小时 88%（`--state=2`）。

![状态 2：CPU 峰值视口缩放与红色菱形标注](docs/screenshots/25_ChartTools_2.jpg)

状态 3：隐藏内存曲线，图例只保留 CPU，放大视口与选中点保留（`--state=3`）。

![状态 3：图例系列切换隐藏内存曲线](docs/screenshots/25_ChartTools_3.jpg)

状态 4：调用 `TChart.SaveToBitmapFile` 导出 `chart25_export.bmp`（880×698），左侧 `TImage` 显示导出预览（`--state=4`）。

![状态 4：导出位图与 TImage 预览](docs/screenshots/25_ChartTools_4.jpg)

状态 5：清除选中点与红色菱形标记，放大视口保留（`--state=5`）。

![状态 5：清除选中点](docs/screenshots/25_ChartTools_5.jpg)

真实鼠标单击曲线峰值：`TDataPointClickTool` 命中“CPU 利用率(%) 第 15 小时 = 88%”并写入日志和状态栏（`tools/realclick25.py`）。

![真实鼠标单击曲线峰值并记录数据点](docs/screenshots/25_ChartTools_6_realclick.jpg)


### 实验 26：TCoolBar 多带工具栏 / 带内嵌搜索面板 / 带动态重排

工程：`demos/26_CoolBarEx/LCLAdv_26_CoolBar.lpr`，启动 `bin/LCLAdv_26_CoolBar.exe`。

状态 1：三个 `TCoolBand` 同排显示——快捷操作（工具条）、搜索与筛选（内嵌编辑框/下拉框/计数）、视图（刷新/重置筛选），主题外观 + `gsDouble` 抓手 + `ShowText=True`（`--state=1`）。

![状态 1：TCoolBar 三带同排](docs/screenshots/26_CoolBar_1.jpg)

状态 2：`Band[1].Visible=False` 隐藏搜索带，其余带自动前移重排（`--state=2`）。

![状态 2：隐藏搜索带并自动重排](docs/screenshots/26_CoolBar_2.jpg)

状态 3：`ShowText=False`，带标题与带首图标隐藏，带内控件左移获得更多空间（`--state=3`）。

![状态 3：关闭带标题文字](docs/screenshots/26_CoolBar_3.jpg)

状态 4：经典外观（`Themed=False`）+ `gsGripper` 抓手 + `GrabWidth=14`（`--state=4`）。

![状态 4：经典外观与抓手宽度](docs/screenshots/26_CoolBar_4.jpg)

状态 5：类型筛选选择“视频”，任务列表过滤为 2 项且计数同步（`--state=5`）。

![状态 5：类型筛选视频](docs/screenshots/26_CoolBar_5.jpg)


## 关于作者

老张（QQ: 600585），GitHub：[PassByYou888](https://github.com/PassByYou888)。

本仓库用于沉淀 Lazarus/FPC LCL 高级控件的可复现实证经验；欢迎通过 Issue / PR 交流，使用前请在本机自行编译验证。

### 实验 27：TLvlGraphControl 自动布局依赖图 / 节点与边样式 / 关键路径高亮

工程：`demos/27_LvlGraphEx/LCLAdv_27_LvlGraph.lpr`，启动 `bin/LCLAdv_27_LvlGraph.exe`。

状态 1：默认 13 节点 / 19 边无环 DAG 从左到右自动分层，节点高度随度数缩放（`--state=1`）。

![状态 1：默认 DAG 自动分层](docs/screenshots/27_LvlGraph_1.jpg)

状态 2：程序化选中「构建」节点，左侧标签与状态栏显示入/出边统计（`--state=2`）。

![状态 2：选中构建节点](docs/screenshots/27_LvlGraph_2.jpg)

状态 3：节点改为椭圆（`lgnsEllipse`）、边改为直线（`lgesStraight`），选中「截图目检」（`--state=3`）。

![状态 3：椭圆节点与直线边](docs/screenshots/27_LvlGraph_3.jpg)

状态 4：悬停「文档」节点，相邻入/出边以高亮色显示（`--state=4`）。

![状态 4：悬停高亮相邻边](docs/screenshots/27_LvlGraph_4.jpg)

状态 5：关键路径 10 条边高亮并选中发布节点「Gitee」（`--state=5`）。

![状态 5：关键路径高亮](docs/screenshots/27_LvlGraph_5.jpg)

### 实验 28：工具流工作台 / 自绘节点画布 / 工具面板拖放 / 参数检查器 / 运行监视

工程：`demos/28_ToolFlowCanvasEx/LCLAdv_28_ToolFlow.lpr`，启动 `bin/LCLAdv_28_ToolFlow.exe`。

状态 1：默认加载 7 节点 / 8 连线“内容生产自动化”工作流，选中“LLM 摘要”，右侧检查器同步属性（`--state=1`）。

![状态 1：默认工作流与选中 LLM 摘要](docs/screenshots/28_ToolFlow_1.jpg)

状态 2：画布 125% 缩放聚焦“条件分支”节点，显示选中边框与缩放后节点卡（`--state=2`）。

![状态 2：125% 缩放聚焦条件分支](docs/screenshots/28_ToolFlow_2.jpg)

状态 3：运行中：手动触发 / HTTP 请求已完成，LLM 摘要运行 62%，活动连线流光与进度条联动（`--state=3`）。

![状态 3：运行中与进度联动](docs/screenshots/28_ToolFlow_3.jpg)

状态 4：运行完成：7 步全部完成，选中“发布站点”，执行列表与总进度 100%（`--state=4`）。

![状态 4：运行完成](docs/screenshots/28_ToolFlow_4.jpg)

状态 5：工具面板搜索“通知”命中 1 项，添加“发送通知”并连接“发布站点→发送通知”形成 8 节点 / 9 连线（`--state=5`）。

![状态 5：搜索并添加发送通知节点](docs/screenshots/28_ToolFlow_5.jpg)

状态 6：Ctrl 多选“HTTP 请求”和“LLM 摘要”，显示多选框与多选摘要检查器（`--state=6`）。

![状态 6：多选节点与摘要检查器](docs/screenshots/28_ToolFlow_6.jpg)


### 实验 29：命令面板与通知中心 / Ctrl+K 模糊搜索 / 自绘候选列表 / 通知队列

工程：`demos/29_CommandPaletteEx/LCLAdv_29_CommandPalette.lpr`，启动 `bin/LCLAdv_29_CommandPalette.exe`。

状态 1：默认命令速查表，29 条命令 / 6 大分类，选中“发布到站点”，左侧统计与最近执行同步（`--state=1`）。

![状态 1：命令速查表与发布到站点选中](docs/screenshots/29_CommandPalette_1.jpg)

状态 2：按 Ctrl+K 打开命令面板，空查询时最近命令置顶并选中首项（`--state=2`）。

![状态 2：命令面板空查询与最近命令置顶](docs/screenshots/29_CommandPalette_2.jpg)

状态 3：搜索“发布”命中 4 条命令：发布到站点、构建发布包、同步到 GitHub、同步到 Gitee（`--state=3`）。

![状态 3：搜索发布命中四条命令](docs/screenshots/29_CommandPalette_3.jpg)

状态 4：搜索“运行”命中 7 条并选中第 2 条“暂停运行”（`--state=4`）。

![状态 4：搜索运行并选中暂停运行](docs/screenshots/29_CommandPalette_4.jpg)

状态 5：执行“发布到站点”后右上角弹出通知卡，进度条 68%，左侧今日执行与最近执行同步刷新（`--state=5`）。

![状态 5：执行发布到站点与通知卡](docs/screenshots/29_CommandPalette_5.jpg)

状态 6：分类筛选“运行”后执行“暂停运行”，通知卡显示队列中还有 2 条待展示（`--state=6`）。

![状态 6：分类筛选与通知队列](docs/screenshots/29_CommandPalette_6.jpg)


### 实验 30：流程大纲与状态编辑器 / TreeView 多选 / 就地重命名 / OwnerDraw 状态下拉

工程：`demos/30_WorkflowOutlineEx/LCLAdv_30_WorkflowOutline.lpr`，启动 `bin/LCLAdv_30_WorkflowOutline.exe`。

状态 1：默认展开全部阶段，选中「实现实验 30 控件」，右侧检查器显示运行中 42%（`--state=1`）。

![状态 1：展开的流程大纲与运行中节点](docs/screenshots/30_WorkflowOutline_1.jpg)

状态 2：Ctrl 多选 3 个跨阶段任务（确认实验清单 / 构建 Windows x64 包 / 归档 G 盘与知识库），检查器显示已选 3 项批量应用（`--state=2`）。

![状态 2：跨阶段多选与批量提示](docs/screenshots/30_WorkflowOutline_2.jpg)

状态 3：按 F2 或「重命名」打开就地编辑器，节点文本全选待输入，日志显示 IsEditing=True（`--state=3`）。

![状态 3：就地重命名编辑器](docs/screenshots/30_WorkflowOutline_3.jpg)

状态 4：多选 3 个任务并点击「标记完成」，状态变已完成且进度 100%，指标卡已完成增至 4（`--state=4`）。

![状态 4：批量标记完成与进度 100%](docs/screenshots/30_WorkflowOutline_4.jpg)

状态 5：折叠阶段 03 / 04，保留阶段汇总行与四色状态图标（`--state=5`）。

![状态 5：折叠两个阶段保留汇总行](docs/screenshots/30_WorkflowOutline_5.jpg)

状态 6：全部阶段折叠，仅显示根与 4 个阶段汇总行，根节点只读汇总 28%（`--state=6`）。

![状态 6：全部折叠的阶段汇总](docs/screenshots/30_WorkflowOutline_6.jpg)
