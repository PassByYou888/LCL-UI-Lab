# 实验清单与实测结论 / Experiments and Findings

> 中文在前，English below.

## 中文

### 01 TreeView / ListView / ToolBar / Splitter

- 目录：`demos/01_TreeListEx`；工程入口：`LCLAdv_01_TreeList.lpr`；可执行文件 `bin/LCLAdv_01_TreeList.exe`。
- 控件：TTreeView、TListView、TToolBar、TToolButton、TPopupMenu、TSplitter、TImageList、TStatusBar
- 展示内容：多列资源管理器骨架：分类树驱动列表过滤，列点击排序、多选复选框、工具条与弹出菜单联动。
- 实测结论：LCL 4.8 的 TListView 没有 Groups/TListGroup；OnCompare 需按 SortDirection 翻转结果；FormShow 早期设 Checked 要先 HandleNeeded。

### 02 StringGrid 自绘 / ValueListEditor / HeaderControl

- 目录：`demos/02_GridsEx`；工程入口：`LCLAdv_02_Grids.lpr`；可执行文件 `bin/LCLAdv_02_Grids.exe`。
- 控件：TStringGrid、TValueListEditor、THeaderControl、TTrackBar、TProgressBar、TTimer
- 展示内容：任务看板表格：OnDrawCell 自绘进度条与状态色块，值列表编辑器联动参数，表头点击与进度条刷新。
- 实测结论：TValueListEditor 不可在 LFM 写 ColCount；运行时连续新增多个键会触发 OS Code 6，应在 LFM 预声明 Strings；TTrackBar 的 TickStyle 与 TickMarks 枚举不能混用。

### 03 数字 / 日期 / 颜色 / 选项组控件

- 目录：`demos/03_InputsEx`；工程入口：`LCLAdv_03_Inputs.lpr`；可执行文件 `bin/LCLAdv_03_Inputs.exe`。
- 控件：TSpinEdit、TFloatSpinEdit、TUpDown、TDateTimePicker、TCalendar、TDateEdit、TColorBox、TColorListBox、TRadioGroup、TCheckGroup
- 展示内容：参数配置表单：一个窗体集中验证数值、日期、颜色与单复选项的赋值、读取和变更事件。
- 实测结论：TDateTimePicker/TDateEdit 的 Date 是 public 非 published，只能在代码赋值；TLabel 多行需 AutoSize=False；TUpDown 用 Associate 绑定编辑框。

### 04 PageControl / FlowPanel / TabControl + Notebook / ScrollBox + Splitter

- 目录：`demos/04_LayoutEx`；工程入口：`LCLAdv_04_Layout.lpr`；可执行文件 `bin/LCLAdv_04_Layout.exe`。
- 控件：TPageControl、TTabSheet、TFlowPanel、TDividerBevel、TTabControl、TNotebook、TPage、TScrollBox、TSplitter
- 展示内容：四种布局方案同窗对照：分页、自动换行流式面板、手工联动的 TabControl+Notebook、可滚动区域加分隔条。
- 实测结论：TNotebook 使用 TPage 而非 TTabSheet；代码切换 ActivePageIndex 后要显式刷新 OnChange；ScrollBox 用 VertScrollBar.Position 控制滚动。

### 05 VirtualTreeView 多列树与复选框

- 目录：`demos/05_VSTEx`；工程入口：`LCLAdv_05_VST.lpr`；可执行文件 `bin/LCLAdv_05_VST.exe`。
- 控件：TLazVirtualStringTree、TVirtualStringTree 数据结构、复选框与懒初始化
- 展示内容：四类根节点各带三个子任务，演示虚拟节点数据、按列取文本、三态复选框与全选统计。
- 实测结论：Lazarus 4.8 使用 TLazVirtualStringTree 而非 TVirtualStringTree；节点数据必须是裸记录且显式设 CheckType=ctCheckBox；事件处理器必须带 Sender。

### 06 TAChart 组合图、饼图与数值标签

- 目录：`demos/06_ChartEx`；工程入口：`LCLAdv_06_Chart.lpr`；可执行文件 `bin/LCLAdv_06_Chart.exe`。
- 控件：TChart、TBarSeries、TLineSeries、TPieSeries、TAxis、TLegend、TChartTitle
- 展示内容：三种运营图表状态：柱线组合、带百分比标签的饼图、带数值标签的纯柱状图。
- 实测结论：需引用 TAChartLazarusPkg 与 TAGraph/TASeries 单元；TChart 的轴、图例与标题均可在 LFM 直接声明，系列数据用 Clear/Add 更新。

### 07 文件浏览与实时过滤控件

- 目录：`demos/07_FileFilterEx`；工程入口：`LCLAdv_07_FileFilter.lpr`；可执行文件 `bin/LCLAdv_07_FileFilter.exe`。
- 控件：TShellTreeView、TShellListView、TFilterComboBox、TListBox、TListFilterEdit、TTreeFilterEdit、TListViewFilterEdit
- 展示内容：演示目录树与文件列表联动、过滤器掩码切换，以及 LazControls 三个 FilterEdit 在输入时实时过滤。
- 实测结论：TFileListBox 在本机构造曾报 OS Code 6，用 TListBox 手工填充替代；示例目录按可执行文件相对路径定位，运行时展示实际路径属正常行为。

### 08 基础输入与显示控件全景

- 目录：`demos/08_BasicsEx`；工程入口：`LCLAdv_08_Basics.lpr`；可执行文件 `bin/LCLAdv_08_Basics.exe`。
- 控件：TEdit、TMaskEdit、TComboBox、TCheckBox、TRadioButton、TProgressBar、TTrackBar、TStringGrid、TColorDialog、TFontDialog、TOpenDialog、TImage
- 展示内容：一页集中验证文本、掩码、下拉、复选、单选、进度与对话框；第二页展示画布与图像显示。
- 实测结论：TComboBox 用 Items.Strings 与 ItemIndex，TStringGrid 适合只读参数表；TLabel 与 TImage 的尺寸需配合 AutoSize=False。

### 09 SynEdit 语法高亮与只读面板

- 目录：`demos/09_SynEditEx`；工程入口：`LCLAdv_09_SynEdit.lpr`；可执行文件 `bin/LCLAdv_09_SynEdit.exe`。
- 控件：TSynEdit、TSynPythonSyn、TSynXMLSyn、TSynGutterLineNumber、TSynGutterMarks
- 展示内容：并排两个 SynEdit：Python 可编辑并统计行/字符，XML 设为只读，验证高亮器与生命周期事件。
- 实测结论：使用 SynEdit 包与 TSynPythonSyn/TSynXMLSyn；TSynPasSyn.Create 本机曾报 OS Code 6，Python/XML 高亮器可用；只读属性 ReadOnly=True 生效。

### 10 菜单、动作列表与状态联动

- 目录：`demos/10_MenuActionsEx`；工程入口：`LCLAdv_10_MenuActions.lpr`；可执行文件 `bin/LCLAdv_10_MenuActions.exe`。
- 控件：TMainMenu、TMenuItem、TActionList、TAction、TToolBar、TSynEdit、TStatusBar
- 展示内容：用 TActionList 驱动主菜单和工具条：新建、打开、保存、显示日志等动作统一启用状态与最近操作记录。
- 实测结论：TAction.Execute 会同步触发所有订阅的菜单项与按钮；动作的 Caption/Hint/Enabled 一处修改全局生效；日志面板便于观察动作派发顺序。

### 11 ListView 多视图与 TreeView 目录

- 目录：`demos/11_ListViewTreeEx`；工程入口：`LCLAdv_11_ListViewTree.lpr`；可执行文件 `bin/LCLAdv_11_ListViewTree.exe`。
- 控件：TListView（vsReport / vsList / vsIcon / vsSmallIcon）、TTreeView、TImageList、TSplitter
- 展示内容：在同一文档管理器内切换报表、复选列表与大图标三种展示，并保持目录树与选中项联动。
- 实测结论：切换 ViewStyle 时列头与图标间距由 LCL 自动处理；vsIcon 需要较大 ImageList；复选状态在切换视图后仍保留。

### 12 SynEdit 搜索、书签与只读装饰

- 目录：`demos/12_SynEditAdvEx`；工程入口：`LCLAdv_12_SynEditAdv.lpr`；可执行文件 `bin/LCLAdv_12_SynEditAdv.exe`。
- 控件：TSynEdit、TSynSearchEngine、TSynBookmarks、TSynGutterLineNumber
- 展示内容：在 12 行 Python 文本上验证大小写不敏感搜索、全部替换、书签放置与跳转，以及搜索结果高亮。
- 实测结论：搜索前设置 SearchEngine.Options；书签通过 TSynBookmarks 管理与跳转；替换后同步刷新统计信息。

### 13 ListBox / ListView 自绘任务面板

- 目录：`demos/13_CustomDrawEx`；工程入口：`LCLAdv_13_CustomDraw.lpr`；可执行文件 `bin/LCLAdv_13_CustomDraw.exe`。
- 控件：TListBox（lbOwnerDrawFixed）、TListView（vsReport + OnCustomDrawItem / OnCustomDrawSubItem）、TPaintBox、TTimer
- 展示内容：自绘任务清单与指标卡：ListBox 画优先级色条与进度，ListView 子项列用自绘绘制状态徽章。
- 实测结论：自绘前先 FillRect 清背景；ListView 的 OnCustomDrawSubItem 需设置 DefaultDraw=False 自行绘制文本；列表刷新用 Invalidate。

### 14 AnchorDocking 多面板停靠工作区

- 目录：`demos/14_AnchorDockEx`；工程入口：`LCLAdv_14_AnchorDock.lpr`；可执行文件 `bin/LCLAdv_14_AnchorDock.exe`。
- 控件：TAnchorDockPanel、TAnchorDockPage、四个窗体单元（主窗、目录树、属性、编辑器）
- 展示内容：模拟 IDE 的三栏停靠布局：目录树、属性检查器与代码编辑器可切换焦点，状态栏显示当前激活面板。
- 实测结论：需引入 AnchorDocking 包；每个停靠页由独立 .lfm/.pas 窗体承载；面板焦点事件可用于同步状态栏与工具栏。

### 15 ListBox / TreeView 拖放重排与真实鼠标拖放

- 目录：`demos/15_DragDropEx`；工程入口：`LCLAdv_15_DragDrop.lpr`；可执行文件 `bin/LCLAdv_15_DragDrop.exe`。
- 控件：TListBox、TTreeView、TDragObject、BeginDrag、OnDragOver、OnDragDrop、MouseDown/MouseMove/MouseUp
- 展示内容：待办列表重排、待办移入已完成、树节点改挂父节点三类拖放；支持程序化状态与真实鼠标拖拽。
- 实测结论：OnDragOver 必须设置 Accept；TreeView 改父节点后要同步 Node.Data 与日志；真实拖放用 MouseMove 触发 BeginDrag(False) 最稳定。

### 16 TListView 虚拟列表 5 万条

- 目录：`demos/16_VirtualListEx`；工程入口：`LCLAdv_16_VirtualList.lpr`；可执行文件 `bin/LCLAdv_16_VirtualList.exe`。
- 控件：TListView（OwnerData=True）、OnData、OnDataFind、OnDataStateChange、TStatusBar
- 展示内容：OwnerData 模式承载 5 万条告警日志：只按可见行取数，支持按级别过滤、序号跳转与倒序浏览。
- 实测结论：OwnerData=True 时不要手动 Items.Add；OnData 通过 Item.Index 从数据源取值；跳转选中后要保证 TopItem 可见并使用 BeginUpdate/EndUpdate。

### 17 SynEdit 代码折叠

- 目录：`demos/17_SynEditFoldEx`；工程入口：`LCLAdv_17_SynEditFold.lpr`；可执行文件 `bin/LCLAdv_17_SynEditFold.exe`。
- 控件：TSynEdit、TSynGutterCodeFolding、TSynJavaScriptSyn、CodeFold 相关 API
- 展示内容：JavaScript 源码演示代码折叠槽的展开/折叠、FoldAll、单行折叠与行号跳转，以及 FoldState 状态显示。
- 实测结论：CodeFoldAction 行号存在 off-by-one 现象，按截图与状态验证实际折叠起始行；折叠槽需配合 TSynGutterCodeFolding。

### 18 SynEdit 双栏多高亮器与独立折叠

- 目录：`demos/18_SynEditMultiEx`；工程入口：`LCLAdv_18_SynEditMulti.lpr`；可执行文件 `bin/LCLAdv_18_SynEditMulti.exe`。
- 控件：两个 TSynMemo、TSynLFMSyn、TSynDiffSyn、TSplitter、独立 TSynGutterCodeFolding
- 展示内容：左栏 LFM 窗体定义、右栏统一 Diff：同一窗体中两个不同高亮器协同多个独立代码折叠容器。
- 实测结论：TSplitter 在 LCL 4.8 没有 Behavior 属性；双 SynMemo 需分别挂高亮器与折叠槽，避免共享折叠状态。

### 19 TreeView 高级自绘：进度条、状态徽章与自定义箭头

- 目录：`demos/19_TreeCustomDrawEx`；工程入口：`LCLAdv_19_TreeCustomDraw.lpr`；可执行文件 `bin/LCLAdv_19_TreeCustomDraw.exe`。
- 控件：TTreeView（OnAdvancedCustomDrawItem / OnCustomDrawArrow）、TTreeNode.DisplayRect、TStatusBar
- 展示内容：交付计划树：在 cdPostPaint 阶段叠加进度条与四色状态徽章，并用 OnCustomDrawArrow 替换默认展开箭头。
- 实测结论：OnCustomDrawItem 只触发 cdPrePaint，叠加内容应在 OnAdvancedCustomDrawItem 的 cdPostPaint 绘制；方法内局部变量不要命名 Canvas；TTreeView 无 RowHeight；Graphics 无 RGB 函数需自建。

### 20 TPlotFunctionPanel 事件驱动函数绘图

- 目录：`demos/20_PlotFunctionEx`；工程入口：`LCLAdv_20_PlotFunction.lpr`；可执行文件 `bin/LCLAdv_20_PlotFunction.exe`。
- 控件：TPlotFunctionPanel、TPlotXAxis/TPlotYAxis、TTrackBar、TRadioGroup、TCheckBox、TStatusBar
- 展示内容：二次函数、正弦叠加、衰减振荡三种预设与 Active 关闭态，展示坐标轴、刻度、网格、标题与线宽联动。
- 实测结论：`lazplotfunction` 包需先用 lazbuild 编译；`OnCalcPlot(const X: TPlotFloat; out Y: TPlotFloat)` 是逐像素采样回调；`XAxis/YAxis` 通过 `Origin/Interval/Ticks/TickMode/GridInterval/GridColor/LegendFormat` 配置；`Caption.Title` 为对象属性；`Active=False` 只保留网格。

### 21 TPlotExpressionPanel 表达式解析与参数绘图

- 目录：`demos/21_PlotExpressionEx`；工程入口：`LCLAdv_21_PlotExpression.lpr`；可执行文件 `bin/LCLAdv_21_PlotExpression.exe`。
- 控件：TPlotExpressionPanel、TFPExpressionParser、TEdit、TRadioGroup、TStatusBar
- 展示内容：可编辑表达式与 a/b/c 参数输入，三种预设及手改表达式实时重绘。
- 实测结论：`Identifiers.AddFloatVariable` 可在运行期改参数；`fpexprpars` 默认**没有**注册 `sin/cos/exp`，需用 `Identifiers.AddFunction('sin','F','F',@cb)` 自建；非法表达式会在绘制阶段抛 `EExprParser` 并弹异常框，UI 应先校验。

### 28 工具流工作台：自绘节点画布、工具面板拖放、参数检查器与运行监视

- 目录：`demos/28_ToolFlowCanvasEx`；工程入口：`LCLAdv_28_ToolFlow.lpr`；可执行文件 `bin/LCLAdv_28_ToolFlow.exe`。
- 控件：TPaintBox（自绘画布 + 双缓冲 TBitmap）、TPanel（拖放宿主）、TListBox（lbOwnerDrawFixed + OnDrawItem）、TValueListEditor、TListView、TProgressBar、TMemo、TEdit、TSplitter、TStatusBar、TButton、TTimer。
- 展示内容：深色页头 + 工具栏（运行/暂停/停止/撤销/重做/删除/适应画布/缩放）+ 左侧 13 个工具的自绘面板（搜索过滤、拖放或双击添加）+ 中间自绘节点画布（世界坐标平移/缩放到 220%、点阵网格、圆角节点卡与端口、贝塞尔连线与箭头、状态着色、运行流光点、框选/多选/12px 吸附、端口拖线、环路拒绝、小地图跳转）+ 右侧参数检查器（TValueListEditor 动态属性行、下拉候选、OnValidate 校验）+ 执行列表（TListView）+ 日志（TMemo）+ 底部 3 段状态栏；`--state=1..6` 复现六张截图。
- 实测要点：① 工具流工作台用“标准 LCL 侧栏 + TPaintBox 自绘画布”组合即可得到完整节点编辑器体验：`TPaintBox` 只画不接拖放，拖放事件要绑定在覆盖客户区的宿主 `TPanel`（`OnDragOver` 设 `Accept=True`，`OnDragDrop` 收坐标），再通过 `(X - ViewX) / Zoom` 换算到世界坐标并吸附 12px 网格；② `TListBox` 自绘项必须 `Style=lbOwnerDrawFixed` 且给固定 `ItemHeight`，`AddObject(Name, TObject(PtrInt(i+1)))` 不能直接存 0（nil 会被当成“无对象”），`OnDrawItem` 里手动 `FillRect` 背景并绘制图标、主副标题和分隔线；③ `TValueListEditor` 适合动态属性检查器：`Strings.Values[Key] := Value` 建行，`ItemProps[Key].ReadOnly := True` 冻结只读行，`ItemProps[Key].EditStyle := esPickList` + `OnGetPickList` 给候选，`OnValidate(ACol, ARow, KeyName, KeyValue)` 拦非法值并回写规范值（回写要用布尔标志防止重入）；`doAutoColResize` 会自动把键列撑到最宽键名，值列剩余宽度有限，参数摘要应简短；④ `TPaintBox.OnPaint` 先绘到与客户区同尺寸的 `TBitmap` 再一次性 `Draw(0,0,Bitmap)`，拖动/缩放无闪烁；`Canvas.Brush.Style := bsClear` 画文字后记得恢复 `bsSolid`；⑤ 滚轮缩放用 `OnMouseWheelUp/Down` 的 `var Handled: Boolean` 置 `True`，坐标用 `Mouse.CursorPos` + `ScreenToClient`；⑥ 鼠标交互用状态机（平移/节点拖动/框选/端口连线/小地图）在 `MouseDown/Move/Up` 中切换，点击节点选中、Ctrl 点选切换多选、空白框选矩形相交、端口 8~11px 命中判定；⑦ 连线前用 BFS 判可达拒绝成环（`Src = Tgt`、重复边、`PathExists(Tgt, Src)`），运行顺序用 Kahn 拓扑排序；⑧ 撤销/重做用快照栈记录节点属性 + 边端点 ID；⑨ `ListItem` 行在 `Items.Clear` 后节点里的引用必须置 nil，重建节点后再 `RunItem := nil`；⑩ 运行监视用 `TTimer` 推进进度并在 `OnPaint` 中联动节点边框/进度条/流光点；⑪ 界面文案较长的日志用 `WordWrap=True`，ListView 的“状态”列要给足宽度避免 “运行 62%” 被省略；⑫ 用 `--state=N` 在 FormShow 后由 `Timer1`（160ms）等真实客户区尺寸就绪再 `FitView` 与状态注入，确保截图与窗口布局一致；⑬ LFM 中不要把 `TValueListEditor` 的复杂 Strings 写死在设计期，运行时按当前选择重建更稳；事件参数不要与本单元/Forms/Controls 已有标识符重名（如 `Active`、`Hint`、`Canvas` 会报 Duplicate identifier）。

### 29 命令面板与通知中心：Ctrl+K 模糊搜索、自绘候选列表与通知队列

- 目录：`demos/29_CommandPaletteEx`；工程入口：`LCLAdv_29_CommandPalette.lpr`；可执行文件 `bin/LCLAdv_29_CommandPalette.exe`。
- 控件：TPanel（浮层卡片）、TListView（命令速查表 + 最近执行）、TListBox（lbOwnerDrawFixed + OnDrawItem 自绘候选）、TEdit（TextHint + OnKeyDown 键盘导航）、TComboBox（分类筛选）、TProgressBar（通知倒计时）、TStatusBar、TTimer、TButton、TLabel。
- 展示内容：1280×800 浅色工作台 + 深色页头。顶部工具栏（打开命令面板 / 通知队列演示 / 分类筛选 / 重置工作区）；左 300px 工作台概览（今日执行 / 可用命令 / 最近命令）+ 最近执行 + 快捷操作；中区 4 列命令速查表（快捷键 / 命令 / 分类 / 说明）支持分类过滤与双击执行；Ctrl+K 居中唤出 700×470 命令面板（深色标题栏、搜索框、命中计数、自绘候选：分类色条 / 标题 / 分类+说明 / 右侧快捷键、底部键盘提示）；右上角通知卡（色条 + 标题 + 消息 + 倒计时进度条 + 队列依次展示）；29 条命令分 5 类（文件与工作区 5、编辑 6、视图 7、运行 5、部署 4、帮助 2）。`--state=1..6` 复现六张截图。
- 实测要点：① **LFM 必须 `{$R *.lfm}`**：Unit1.pas 的 `implementation` 前漏掉该指令时编译仍能通过，但窗体资源不会链接，运行时创建的是空 TForm（无组件、无 OnCreate、窗口尺寸 0×0 或默认 336×279），且没有任何异常；排查“程序启动但看不到主窗/截图工具报 NO_WINDOW”时先查 `{$R *.lfm}`；② **TPanel 没有 `Layout` 属性**：`Layout = tlCenter` 只属于 TLabel 等，写进 TPanel 的 LFM 会抛 `EReadError: Unknown property "Layout"`；改完 `.lfm` 必须 `lazbuild -B` 强制重编资源，普通增量构建不会重新打包 LFM；③ **TStatusBar 必须显式 `SimplePanel = False`**：LCL 的 TStatusBar 默认 SimplePanel=True，只显示 `SimpleText`，`Panels[0].Text` 赋值成功但状态栏一片空白；在 LFM 补 `SimplePanel = False`，且 StatusBar 节点要排在 Align=alClient 的 PanelBody 之前才能正确占到底部；④ 命令面板用 `TPanel + TEdit + 自绘 TListBox` 组合：TEdit 的 `TextHint` 作占位提示，Windows 下获得焦点时隐藏 cue banner，空查询截图时用 `ListBoxPalette.SetFocus` 保持提示可见；`TListBox.Style=lbOwnerDrawFixed` + `ItemHeight=46`，`OnDrawItem` 每行先 `FillRect`，再画左侧 4px 分类色条、粗体标题、第二行分类·说明、右对齐快捷键；选中行换浅蓝底并用 `DrawItem.TextRect` 限宽；⑤ 键盘交互：窗体 `KeyPreview=True`，`OnKeyDown` 处理 Ctrl+K 开关面板与 F11；搜索框 `OnKeyDown` 处理 Esc 关闭、Up/Down 移动 `ItemIndex`（配 `SetFocus` 与 `Invalidate`）、Enter 执行并把 `Key := 0` 吞掉；⑥ 模糊匹配用自定义评分：标题 / 分类 / 快捷键 / 说明 / 关键词全子串与中文子序列加权，空查询时按最近执行时间把最近命令置顶；⑦ 通知队列用 `TStringList` 存 `标题#1消息#1颜色#1自动隐藏`，`ShowNextToast` 出队显示，`TTimer`(100ms) 每次把 `ProgressBar.Position` 减 2，归零自动隐藏并展示下一条，截图状态先停 Timer 固定进度值；⑧ 最近执行列表去重后置顶并用 `TListView` 两列刷新，执行命令时同步更新概览 3 个指标与状态栏。

### 30 流程大纲与状态编辑器：TreeView 多选 / 就地重命名 / 状态图标与 OwnerDraw 状态下拉

- 目录：`demos/30_WorkflowOutlineEx`；工程入口：`LCLAdv_30_WorkflowOutline.lpr`；可执行文件 `bin/LCLAdv_30_WorkflowOutline.exe`。
- 控件：TTreeView（`OnCreateNodeClass` 自定义 `TOutlineNode`、`MultiSelect` + `MultiSelectStyle`、`RowSelect`、`StateImages` + `StateIndex`、`OnEditing/OnEdited/OnEditingEnd`、`OnSelectionChanged`、`OnKeyDown`、`IsEditing`、`ScrollBars`）、TComboBox（`csOwnerDrawFixed` + `ItemHeight=46` + `OnDrawItem` + `OnMeasureItem`）、TProgressBar、TPanel、TEdit、TMemo、TStatusBar、TImageList、TTimer、TButton、TLabel、TShape。
- 展示内容：1280×800 现代浅色“流程大纲与状态编辑器”：68px 深色页头（标题 + 副标题 + “F2 重命名 · Space 切换状态”徽标）+ 52px 工具栏（重命名 F2 / 切换状态 / 标记完成 / 展开全部 / 折叠全部 / 重置 / Ctrl·Shift 多选提示）+ 4 个指标卡（任务 11 / 运行中 2 / 阻塞 2 / 已完成 1）；左侧白卡 `TreeOutline` 为 v1.9.0 发布流水线大纲（根 + 4 阶段 + 11 任务 = 16 节点，四色状态圆点、阶段/根自动汇总、多选整行高亮、就地编辑）；右侧白卡节点检查器（选中名称与选中数、OwnerDraw 状态下拉双行、进度条与百分比、负责人、四状态图例、可换行日志、脚注）；底部 3 段状态栏；`ImageListState` 存 4 个 18×18 状态圆点，`TimerState` 650ms 在状态 3 打开就地编辑器。
- 6 个状态：① 默认展开选中“实现实验 30 控件”（运行中 42%）；② Ctrl 多选 3 个跨阶段任务（确认实验清单 / 构建 Windows x64 包 / 归档 G 盘与知识库），检查器显示“已选 3 项 · 批量应用”；③ F2/重命名打开就地编辑器，节点文本全选（日志 `IsEditing=True`）；④ 批量标记已完成，状态圆点变绿、进度 100%、指标卡已完成 4；⑤ 折叠阶段 03/04；⑥ 全部折叠仅余根与 4 个阶段汇总行。`--state=1..6` 复现六张截图。
- 实测要点：① **`TTreeView` / `TComboBox` 在 LCL 4.8 不发布 `DoubleBuffered`**：写进 LFM 启动即弹 `EReadError: Unknown property "DoubleBuffered"`，窗体退化为 551×154 错误框；② **`TTreeNode.EditText: Boolean` 的返回值语义**：它返回的是调用前的 `tvsIsEditing in FStates`（即调用前是否已在编辑），而不是本次 `BeginEditing` 是否成功，首次调用必为 False；判断编辑器是否打开要用 `TreeOutline.IsEditing`（调用 `N.EditText` 之后读）；③ **`TProgressBar` 没有 `BarColor` 属性**，LCL 4.8 只保留 Style/Smooth/BarShowText 等，颜色交给系统主题；④ **`DrawText` 不可用**：FPC/RTL 无该函数，改用 `Canvas.TextRect(R, X, Y, Text)` 画自绘双行文本；⑤ **`ScrollBars=ssVertical`**：TTreeView 默认会一直显示横向滚动条，占掉底部空白并显得未完成，显式只保留竖向即可；⑥ **`MemoLog.WordWrap=True`**：TMemo 只设 `ScrollBars=ssVertical` 而 `WordWrap=False` 时长日志会被右边界裁掉，开启换行后整段可读；⑦ **多选读取**：遍历 `Node.Selected or Node.MultiSelected`，阶段/根只读汇总（`Node.Parent <> nil` 且有子节点则拒绝直接改状态），叶子任务才可编辑；`ApplyStatusToSelected` 用 `ChangedCount` 局部名避免与环境标识符冲突；⑧ **汇总算法**：阶段/根状态按子节点优先级“阻塞 > 已完成 > 运行中 > 待处理”汇总，进度取子任务平均；⑨ **就地编辑事件链**：`OnCreateNodeClass` 赋 `NodeClass := TOutlineNode`，`OnEditing` 设 `AllowEdit := Node.Parent <> nil`，`OnEdited` 的 `var S` 做 Trim、40 字上限、空值回退，`OnEditingEnd` 刷新检查器；⑩ **截图注意**：`shotwin_clean.py` 会 `ShowWindow(SW_MINIMIZE)` 再还原，导致就地编辑器失焦提交；抓编辑态改用不最小化窗口的脚本（`ShowWindow(SW_SHOW)` + `SetForegroundWindow`）才能拍到选中文本的编辑框。


## English

### 01 TreeView / ListView / ToolBar / Splitter

- Folder: `demos/01_TreeListEx`; project entry: `LCLAdv_01_TreeList.lpr`; executable: `bin/LCLAdv_01_TreeList.exe`.
- Controls: TTreeView, TListView, TToolBar, TToolButton, TPopupMenu, TSplitter, TImageList, TStatusBar
- What it shows: A multi-column explorer skeleton: a category tree filters the list, with column sorting, checkboxes, toolbar and popup menu actions.
- Findings: LCL 4.8 TListView has no Groups/TListGroup; OnCompare must flip by SortDirection; setting Checked early in FormShow needs HandleNeeded first.

### 02 StringGrid custom draw / ValueListEditor / HeaderControl

- Folder: `demos/02_GridsEx`; project entry: `LCLAdv_02_Grids.lpr`; executable: `bin/LCLAdv_02_Grids.exe`.
- Controls: TStringGrid, TValueListEditor, THeaderControl, TTrackBar, TProgressBar, TTimer
- What it shows: A task board grid: OnDrawCell paints progress bars and status chips, a value list editor changes settings, and header clicks refresh progress.
- Findings: TValueListEditor must not set ColCount in LFM; adding multiple keys at runtime can raise OS Code 6, so predeclare Strings; do not confuse TTrackBar TickStyle with TickMarks.

### 03 Numeric / date / color / option group controls

- Folder: `demos/03_InputsEx`; project entry: `LCLAdv_03_Inputs.lpr`; executable: `bin/LCLAdv_03_Inputs.exe`.
- Controls: TSpinEdit, TFloatSpinEdit, TUpDown, TDateTimePicker, TCalendar, TDateEdit, TColorBox, TColorListBox, TRadioGroup, TCheckGroup
- What it shows: A settings form that exercises numeric, date, color, radio and check group controls through assignment, reading and change events.
- Findings: Date on TDateTimePicker/TDateEdit is public, not published, so assign it in code; multiline TLabel needs AutoSize=False; TUpDown binds an edit via Associate.

### 04 PageControl / FlowPanel / TabControl + Notebook / ScrollBox + Splitter

- Folder: `demos/04_LayoutEx`; project entry: `LCLAdv_04_Layout.lpr`; executable: `bin/LCLAdv_04_Layout.exe`.
- Controls: TPageControl, TTabSheet, TFlowPanel, TDividerBevel, TTabControl, TNotebook, TPage, TScrollBox, TSplitter
- What it shows: Four layout strategies in one form: pages, an auto-wrapping flow panel, manually synchronized TabControl and Notebook, and a scroll box with splitter.
- Findings: TNotebook uses TPage, not TTabSheet; refresh OnChange explicitly after switching ActivePageIndex; use VertScrollBar.Position to scroll TScrollBox.

### 05 VirtualTreeView multi-column tree and checkboxes

- Folder: `demos/05_VSTEx`; project entry: `LCLAdv_05_VST.lpr`; executable: `bin/LCLAdv_05_VST.exe`.
- Controls: TLazVirtualStringTree, virtual node data records, checkboxes and lazy child initialization
- What it shows: Four root groups with three child tasks each demonstrate virtual node data, per-column text, tri-state checkboxes and selection totals.
- Findings: Lazarus 4.8 exposes TLazVirtualStringTree rather than TVirtualStringTree; node data must be plain records with CheckType=ctCheckBox; event handlers must include Sender.

### 06 TAChart combo chart, pie chart and value labels

- Folder: `demos/06_ChartEx`; project entry: `LCLAdv_06_Chart.lpr`; executable: `bin/LCLAdv_06_Chart.exe`.
- Controls: TChart, TBarSeries, TLineSeries, TPieSeries, TAxis, TLegend, TChartTitle
- What it shows: Three operations-chart states: bar-plus-line combo, pie chart with percentage labels, and bars with numeric labels.
- Findings: Requires TAChartLazarusPkg with TAGraph/TASeries units; axes, legend and title can be declared in LFM, while series data updates via Clear/Add.

### 07 File browsing and live filter controls

- Folder: `demos/07_FileFilterEx`; project entry: `LCLAdv_07_FileFilter.lpr`; executable: `bin/LCLAdv_07_FileFilter.exe`.
- Controls: TShellTreeView, TShellListView, TFilterComboBox, TListBox, TListFilterEdit, TTreeFilterEdit, TListViewFilterEdit
- What it shows: Demonstrates shell tree and file list synchronization, filter mask switching, and live filtering with three LazControls FilterEdit controls.
- Findings: TFileListBox construction raised OS Code 6 locally, so a manually filled TListBox replaces it; the sample folder resolves relative to the executable, and showing the runtime path is expected.

### 08 Core input and display controls

- Folder: `demos/08_BasicsEx`; project entry: `LCLAdv_08_Basics.lpr`; executable: `bin/LCLAdv_08_Basics.exe`.
- Controls: TEdit, TMaskEdit, TComboBox, TCheckBox, TRadioButton, TProgressBar, TTrackBar, TStringGrid, TColorDialog, TFontDialog, TOpenDialog, TImage
- What it shows: One page exercises text, masks, combos, checkboxes, radio buttons, progress and dialogs; a second page shows canvas drawing and image display.
- Findings: TComboBox uses Items.Strings and ItemIndex; TStringGrid suits a read-only parameter table; multi-line TLabel and TImage need AutoSize=False.

### 09 SynEdit syntax highlighting and read-only pane

- Folder: `demos/09_SynEditEx`; project entry: `LCLAdv_09_SynEdit.lpr`; executable: `bin/LCLAdv_09_SynEdit.exe`.
- Controls: TSynEdit, TSynPythonSyn, TSynXMLSyn, TSynGutterLineNumber, TSynGutterMarks
- What it shows: Two side-by-side SynEdit controls: editable Python with line/character stats and a read-only XML pane, exercising highlighters and lifecycle events.
- Findings: Uses the SynEdit package with TSynPythonSyn/TSynXMLSyn; TSynPasSyn.Create raised OS Code 6 locally, while Python/XML highlighters work; ReadOnly=True works.

### 10 Menus, action list and status synchronization

- Folder: `demos/10_MenuActionsEx`; project entry: `LCLAdv_10_MenuActions.lpr`; executable: `bin/LCLAdv_10_MenuActions.exe`.
- Controls: TMainMenu, TMenuItem, TActionList, TAction, TToolBar, TSynEdit, TStatusBar
- What it shows: Uses TActionList to drive the main menu and toolbar: new, open, save and show-log actions share enabled state and history.
- Findings: TAction.Execute updates every subscribed menu item and button; Caption/Hint/Enabled changes apply globally; the log pane shows action dispatch order.

### 11 ListView view modes and TreeView navigation

- Folder: `demos/11_ListViewTreeEx`; project entry: `LCLAdv_11_ListViewTree.lpr`; executable: `bin/LCLAdv_11_ListViewTree.exe`.
- Controls: TListView (vsReport / vsList / vsIcon / vsSmallIcon), TTreeView, TImageList, TSplitter
- What it shows: A document manager switches among report, checklist and large-icon views while keeping the tree and selection synchronized.
- Findings: LCL adjusts columns and icon spacing when ViewStyle changes; vsIcon needs a large ImageList; checked state survives view switches.

### 12 SynEdit search, bookmarks and read-only decorations

- Folder: `demos/12_SynEditAdvEx`; project entry: `LCLAdv_12_SynEditAdv.lpr`; executable: `bin/LCLAdv_12_SynEditAdv.exe`.
- Controls: TSynEdit, TSynSearchEngine, TSynBookmarks, TSynGutterLineNumber
- What it shows: Exercises case-insensitive search, replace-all, bookmark toggling and jumping, plus search highlights on 12 lines of Python.
- Findings: Configure SearchEngine.Options before searching; TSynBookmarks manages bookmark toggles and jumps; refresh stats after replacement.

### 13 ListBox and ListView custom-drawn task panel

- Folder: `demos/13_CustomDrawEx`; project entry: `LCLAdv_13_CustomDraw.lpr`; executable: `bin/LCLAdv_13_CustomDraw.exe`.
- Controls: TListBox (lbOwnerDrawFixed), TListView (vsReport + OnCustomDrawItem / OnCustomDrawSubItem), TPaintBox, TTimer
- What it shows: Custom-drawn task list and metric cards: ListBox paints priority bars and progress, while ListView subitems draw status chips.
- Findings: FillRect the background before custom painting; set DefaultDraw=False in OnCustomDrawSubItem to draw text yourself; refresh with Invalidate.

### 14 AnchorDocking multi-pane workspace

- Folder: `demos/14_AnchorDockEx`; project entry: `LCLAdv_14_AnchorDock.lpr`; executable: `bin/LCLAdv_14_AnchorDock.exe`.
- Controls: TAnchorDockPanel, TAnchorDockPage, four form units (main, tree, properties, editor)
- What it shows: An IDE-like three-pane docking layout: tree, property inspector and code editor can take focus, with the active pane shown in the status bar.
- Findings: Requires the AnchorDocking package; each dock page lives in its own .lfm/.pas form; pane focus events synchronize status bar and toolbar.

### 15 ListBox and TreeView drag-drop reorder plus real mouse drag

- Folder: `demos/15_DragDropEx`; project entry: `LCLAdv_15_DragDrop.lpr`; executable: `bin/LCLAdv_15_DragDrop.exe`.
- Controls: TListBox, TTreeView, TDragObject, BeginDrag, OnDragOver, OnDragDrop, MouseDown/MouseMove/MouseUp
- What it shows: Three drag-drop cases: reorder todo items, move todo to done, and reparent tree nodes; supports scripted states and real mouse dragging.
- Findings: OnDragOver must set Accept; after reparenting update Node.Data and the log; real dragging works best by calling BeginDrag(False) from MouseMove.

### 16 TListView owner-data virtual list with 50,000 rows

- Folder: `demos/16_VirtualListEx`; project entry: `LCLAdv_16_VirtualList.lpr`; executable: `bin/LCLAdv_16_VirtualList.exe`.
- Controls: TListView (OwnerData=True), OnData, OnDataFind, OnDataStateChange, TStatusBar
- What it shows: OwnerData mode holds 50,000 alert rows, fetching only visible items and supporting severity filtering, index jump and reverse order.
- Findings: Do not call Items.Add with OwnerData=True; OnData maps Item.Index to the data source; use BeginUpdate/EndUpdate and keep TopItem visible after jumping.

### 17 SynEdit code folding

- Folder: `demos/17_SynEditFoldEx`; project entry: `LCLAdv_17_SynEditFold.lpr`; executable: `bin/LCLAdv_17_SynEditFold.exe`.
- Controls: TSynEdit, TSynGutterCodeFolding, TSynJavaScriptSyn, CodeFold API
- What it shows: JavaScript source exercises folding gutter expand/collapse, FoldAll, single-line folding, line jumps and FoldState readout.
- Findings: CodeFoldAction line indexing showed an off-by-one effect locally; verify the collapsed start line visually; folding gutter requires TSynGutterCodeFolding.

### 18 SynEdit dual-pane multi-highlighter and independent folding

- Folder: `demos/18_SynEditMultiEx`; project entry: `LCLAdv_18_SynEditMulti.lpr`; executable: `bin/LCLAdv_18_SynEditMulti.exe`.
- Controls: Two TSynMemo controls, TSynLFMSyn, TSynDiffSyn, TSplitter, independent TSynGutterCodeFolding
- What it shows: Left pane shows an LFM form definition, right pane a unified diff: two highlighters with independent folding containers in one form.
- Findings: TSplitter has no Behavior property in LCL 4.8; each TSynMemo needs its own highlighter and folding gutter to avoid shared fold state.

### 19 TreeView advanced custom draw: progress bars, status chips and custom arrows

- Folder: `demos/19_TreeCustomDrawEx`; project entry: `LCLAdv_19_TreeCustomDraw.lpr`; executable: `bin/LCLAdv_19_TreeCustomDraw.exe`.
- Controls: TTreeView (OnAdvancedCustomDrawItem / OnCustomDrawArrow), TTreeNode.DisplayRect, TStatusBar
- What it shows: Delivery plan tree: overlays progress bars and four-color status chips in cdPostPaint, and replaces default expand arrows with OnCustomDrawArrow.
- Findings: OnCustomDrawItem only fires cdPrePaint, so overlay drawing belongs in OnAdvancedCustomDrawItem at cdPostPaint; avoid naming locals Canvas; TTreeView has no RowHeight; Graphics lacks RGB, so provide a helper.

### 22 AnchorDocking manual float and layout persistence

- Folder: `demos/22_AnchorFloatPersistEx`; project entry: `LCLAdv_22_AnchorFloat.lpr`; executable: `bin/LCLAdv_22_AnchorFloat.exe`.
- Controls: TAnchorDockPanel, TAnchorDockMaster, TXMLConfigStorage, TButton, TStatusBar, TLabel
- What it shows: Three-pane docked workspace; `ManualFloat` pops the properties panel into a top-level floating window; XML layout save/load restores the floating state after redocking; reset returns all panels.
- Findings: `ManualFloat` calls `GetAnchorSite(AControl).Undock`, producing a `TAnchorDockHostSite` (TCustomForm) top-level window; save requires `SaveLayoutToConfig` + `SaveSettingsToConfig` + `WriteToDisk`; load uses `TXMLConfigStorage.Create(File, True)`, `LoadLayoutFromConfig(XMLConfig, True)` and `LoadSettingsFromConfig`; keep `OnCreateControl` returning existing forms by Name so loading reuses them; runtime `Caption`/`BorderStyle` of the floating host are not persisted by the layout XML.

### 22 AnchorDocking 手动浮动与布局持久化

- 目录：`demos/22_AnchorFloatPersistEx`；工程入口：`LCLAdv_22_AnchorFloat.lpr`；可执行文件 `bin/LCLAdv_22_AnchorFloat.exe`。
- 控件：TAnchorDockPanel、TAnchorDockMaster、TXMLConfigStorage、TButton、TStatusBar、TLabel。
- 展示内容：三栏停靠工作区；`ManualFloat` 把属性面板弹出为顶层浮动窗口；保存 XML 布局后重新停靠再加载可恢复浮动状态；重置按钮恢复全部面板。
- 实测要点：`ManualFloat` 内部 `GetAnchorSite(AControl).Undock`，产出顶层 `TAnchorDockHostSite`（TCustomForm）窗口；保存需 `SaveLayoutToConfig` + `SaveSettingsToConfig` 后再 `WriteToDisk`；加载用 `TXMLConfigStorage.Create(File, True)` 与 `LoadLayoutFromConfig(XMLConfig, True)`、`LoadSettingsFromConfig`；`OnCreateControl` 按 Name 返回已有存活窗体；浮动宿主运行时设置的 `Caption`/`BorderStyle` 不会由布局 XML 恢复。

### 23 LazReport bands, embedded preview and HTML export

- Folder: `demos/23_LazReportEx`; project entry: `LCLAdv_23_LazReport.lpr`; executable: `bin/LCLAdv_23_LazReport.exe`; report template: `demos/23_LazReportEx/report23.lrf`.
- Controls: TfrReport, TfrBandView (btReportTitle / btPageHeader / btMasterData / btReportSummary), TfrMemoView, TfrDBDataSet, TfrPreview, TBufDataset, TfrHTMExportFilter.
- What it shows: A `.lrf` report template bound to a runtime-created TBufDataset through TfrDBDataSet, rendered into an embedded TfrPreview; states cover 6/8 rows, PageWidth/OnePage zoom and ExportTo HTML.
- Findings: On this machine (FPC 3.2.2 / Lazarus 4.8) the first `TfrReport.Create` can raise `EOSError: System error, (OS Code 6)` inside `UpdateObjectStringResources`; pre-creating and freeing one `TfrReport` after `Application.Initialize` warms the resource path so later creates succeed. `TBufDataset.FieldDefs` streamed from LFM also raises OS Code 6, so create fields at runtime with `FieldDefs.Add` + `CreateDataset`. `TfrPreview.Zoom` is a percentage (100 = 100%, 1.0 shrinks to 1%). LazReport renders A4 at 794x1123 px (96 dpi); designing at 1900x2770 pushes columns/text outside the page and they disappear. `OnGetValue` uses `procedure(const ParName: string; var ParValue: Variant)`. Export uses `ExportTo(TfrHTMExportFilter, FileName)` from `LR_E_HTM`.

### 23 LazReport 报表多带、内嵌预览与 HTML 导出

- 目录：`demos/23_LazReportEx`；工程入口：`LCLAdv_23_LazReport.lpr`；可执行文件 `bin/LCLAdv_23_LazReport.exe`；报表模板 `demos/23_LazReportEx/report23.lrf`。
- 控件：TfrReport、TfrBandView（btReportTitle / btPageHeader / btMasterData / btReportSummary）、TfrMemoView、TfrDBDataSet、TfrPreview、TBufDataset、TfrHTMExportFilter。
- 展示内容：`.lrf` 模板经 TfrDBDataSet 绑定运行时创建的 TBufDataset，渲染到内嵌 TfrPreview；状态覆盖 6/8 行数据、PageWidth/OnePage 缩放与 HTML 导出。
- 实测要点：本机（FPC 3.2.2 / Lazarus 4.8）首次 `TfrReport.Create` 可能在 `UpdateObjectStringResources` 内抛 `EOSError: System error, (OS Code 6)`，在 `Application.Initialize` 后先创建并释放一个 TfrReport 预热即可正常；`TBufDataset.FieldDefs` 写在 LFM 里也报 OS Code 6，改为运行时 `FieldDefs.Add` + `CreateDataset`；`TfrPreview.Zoom` 是百分比（100 才是 100%，1.0 会缩成 1%）；LazReport 的 A4 实际按 794x1123（96 dpi）渲染，按 1900x2770 设计会让右侧列和文字越界不显示；`OnGetValue` 签名为 `procedure(const ParName: string; var ParValue: Variant)`；导出用 `ExportTo(TfrHTMExportFilter, 文件名)`。

### 24 TTaskDialog native task dialog and emulated query fallback

- Folder: `demos/24_TaskDialogEx`; project entry: `LCLAdv_24_TaskDialog.lpr`; executable: `bin/LCLAdv_24_TaskDialog.exe`; manifest resources: `LCLAdv_24_TaskDialog.manifest`, `.rc`, `.res`.
- Controls: TTaskDialog, TTaskDialogButtons, TTaskDialogProgressBar, TTaskDialogRadioButtonItem, TTimer, TStatusBar.
- What it shows: Six task-dialog scenarios: information prompt with expanded details and footer, warning with verification checkbox, custom command links with `CommandLinkHint`, radio button task group, `OnTimer`-driven progress bar, and `SimpleQuery` input.
- Findings: The executable needs a Common Controls v6 manifest embedded (`windres -i .rc -o .res --target=pe-x86-64 --output-format=coff`, then `{$R '...res'}` in `.lpr`). Without it, `TaskDialogIndirect(nil,nil,nil,nil)` does not return `E_INVALIDARG`, `TaskDialogIndirectAvailable` stays False, and LCL silently uses the emulated task dialog (`taskdlgemulation.pp`): emulated command links are TBitBtn controls that truncate captions and only keep `CommandLinkHint` as a hover Hint. With the manifest, native command links show the second-line description, buttons use the Windows theme, and `tfVerificationFlagChecked` round-trips the checkbox. `SimpleQuery` forces the emulated dialog by design in LCL 4.8 (`(tfSimpleQuery in Flags) and (SimpleQuery <> '')`). Use `tfExpandedByDefault` (not tfExpandByDefault); `TTaskDialog.RadioButton` is read-only — set `RadioButtons[0].Default := True`; `OnButtonClicked` is `(Sender: TObject; AModalResult: TModalResult; var ACanClose: Boolean)`; `OnTimer` is `(Sender: TObject; TickCount: Cardinal; var Reset: Boolean)`; call `Execute(Handle)`.

### 24 TTaskDialog 原生任务对话框与仿真查询回退

- 目录：`demos/24_TaskDialogEx`；工程入口：`LCLAdv_24_TaskDialog.lpr`；可执行文件 `bin/LCLAdv_24_TaskDialog.exe`；清单资源：`LCLAdv_24_TaskDialog.manifest`、`.rc`、`.res`。
- 控件：TTaskDialog、TTaskDialogButtons、TTaskDialogProgressBar、TTaskDialogRadioButtonItem、TTimer、TStatusBar。
- 展示内容：六个任务对话框场景——信息确认（展开详情与页脚）、警告与验证复选框、带 `CommandLinkHint` 的自定义命令链接、单选任务按钮组、`OnTimer` 驱动的进度条、`SimpleQuery` 查询输入。
- 实测要点：必须给 exe 嵌入 Common Controls v6 manifest（`windres -i .rc -o .res --target=pe-x86-64 --output-format=coff`，`.lpr` 中 `{$R '...res'}`）。没有 manifest 时 `TaskDialogIndirect(nil,nil,nil,nil)` 不返回 `E_INVALIDARG`，`TaskDialogIndirectAvailable` 为 False，LCL 静默改用仿真任务对话框（`taskdlgemulation.pp`）：仿真的命令链接是 TBitBtn，标题被截断且 `CommandLinkHint` 只作为悬浮 Hint，不显示第二行说明。嵌入后原生命令链接可显示说明、按钮套用 Windows 主题、`tfVerificationFlagChecked` 可回读复选框状态。`SimpleQuery` 在 LCL 4.8 源码中被强制走仿真分支。标志名是 `tfExpandedByDefault`（不是 tfExpandByDefault）；`TTaskDialog.RadioButton` 只读，默认单选需 `RadioButtons[0].Default := True`；`OnButtonClicked` 签名 `(Sender: TObject; AModalResult: TModalResult; var ACanClose: Boolean)`；`OnTimer` 签名 `(Sender: TObject; TickCount: Cardinal; var Reset: Boolean)`；调用 `Execute(Handle)` 传父窗口句柄。

### 25 TAChart interactive toolset: datapoint tools, viewport zoom and bitmap export

- Folder: `demos/25_ChartToolsEx`; project entry: `LCLAdv_25_ChartTools.lpr`; executable: `bin/LCLAdv_25_ChartTools.exe`.
- Controls: TChart, TLineSeries, TChartToolset, TDataPointClickTool, TDataPointHintTool, TZoomDragTool, TPanDragTool, TImage, TTimer, TStatusBar.
- What it shows: 24-hour CPU/memory dual series; buttons reset the overview, locate the CPU peak (zoom to hours 11..19 and 45..95%), toggle the memory series through `Active`, export `chart25_export.bmp` into a `TImage` preview, and clear the selected marker. `--state=1..5` reproduces the screenshots; a real mouse click on the peak verifies the datapoint tool.
- Findings: `TDataPointClickTool` must set `Shift = [ssLeft]` explicitly; with the default `[]` the click does not reach `OnPointClick`. Programmatic zoom must assign `Chart1.LogicalExtent := DoubleRect(xmin, ymin, xmax, ymax)` (`TAGeometry`); setting `BottomAxis.Range`/`LeftAxis.Range` did not clip the curves in LCL 4.8. `TZoomDragTool` uses `Shift=[ssShift, ssLeft]`, `TPanDragTool` uses `[ssCtrl, ssLeft]`. Hover text is returned via `TDataPointHintTool.OnHint(ATool, APoint, var AHint)`. `TLineSeries.Active := False` hides a legend series; `ShowInLegend` controls legend visibility. `TChart.SaveToBitmapFile` exports the current chart, load it with `TImage.Picture.LoadFromFile`. Reader callbacks: `OnPointClick(ATool: TChartTool; APoint: TPoint)`; cast `TDatapointTool(ATool)` for `Series` and `PointIndex`.

### 26 TCoolBar multi-band toolbar: embedded controls, ShowText metrics and live band reflow

- Folder: `demos/26_CoolBarEx`; project entry: `LCLAdv_26_CoolBar.lpr`; executable: `bin/LCLAdv_26_CoolBar.exe`.
- Controls: TCoolBar, TCoolBand, TToolBar, TToolButton, TPanel, TEdit, TComboBox, TListView, TSpinEdit, TSplitter, TStatusBar, TImageList, TTimer.
- What it shows: A downloader-style window with three `TCoolBand` items in one row: Quick Actions hosting a `TToolBar` (new/start/pause), Search and Filter hosting an embedded `TPanel` with `TEdit + TComboBox + count label`, and View hosting refresh/reset toolbar buttons. The left panel toggles the search band, `ShowText`, themed/classic look, grabber style and width, and `FixedOrder`; the right `TListView` filters seven mock tasks by name and type. `--state=1..5` reproduces the five screenshots.
- Findings: `TCoolBand.Text` streamed from LFM leaves `FTextWidth` and `FTextHeight` at 0 because `TCustomCoolBar.DoFontChanged` exits early when `Canvas.HandleAllocated` is False during window creation; the caption is then drawn at the wrong place over the band control and clipped at the bottom. Workaround: in `FormShow`, access `CoolBar1.Canvas.Handle`, nudge `Font.Height` (set -1 then restore) to trigger `DoFontChanged`, and clear/restore each band's `Text` to call `CalcTextWidth`. Layout order inside a band with `ShowText=True` is grabber, image, caption, then control; band width must fit caption + icon + control, and the sum of visible widths plus dividers must stay below the client width or bands wrap to a new row. `Band.Visible := False` also hides the hosted control and reflows remaining bands. `ShowText := False` hides captions and band header icons, moving controls left. `Themed := False` switches to classic background; `GrabStyle` (`gsDouble`/`gsGripper` etc.) and `GrabWidth` repaint immediately; `OnChange` fires on band layout changes.

### 25 TAChart 交互工具集：数据点工具、视口缩放与位图导出

- 目录：`demos/25_ChartToolsEx`；工程入口：`LCLAdv_25_ChartTools.lpr`；可执行文件 `bin/LCLAdv_25_ChartTools.exe`。
- 控件：TChart、TLineSeries、TChartToolset、TDataPointClickTool、TDataPointHintTool、TZoomDragTool、TPanDragTool、TImage、TTimer、TStatusBar。
- 展示内容：24 小时 CPU/内存双曲线；按钮覆盖全景重置、定位 CPU 峰值（视口缩放到 11..19 小时、45..95%）、`Active` 切换内存曲线、`chart25_export.bmp` 导出到 `TImage` 预览、清除选中点；`--state=1..5` 复现截图，真实鼠标单击曲线峰值验证数据点工具。
- 实测要点：`TDataPointClickTool` 必须显式设置 `Shift = [ssLeft]`，默认空集合不会触发 `OnPointClick`；程序化缩放必须赋值 `Chart1.LogicalExtent := DoubleRect(xmin, ymin, xmax, ymax)`（`TAGeometry` 单元），直接改 `BottomAxis.Range`/`LeftAxis.Range` 在 LCL 4.8 中不会裁剪曲线；`TZoomDragTool` 用 `Shift=[ssShift, ssLeft]`、`TPanDragTool` 用 `[ssCtrl, ssLeft]`；悬停文本在 `TDataPointHintTool.OnHint(ATool, APoint, var AHint)` 返回；`TLineSeries.Active := False` 隐藏图例系列，`ShowInLegend` 控制是否进图例；`TChart.SaveToBitmapFile` 导出后用 `TImage.Picture.LoadFromFile` 加载；点击回调 `OnPointClick(ATool: TChartTool; APoint: TPoint)` 中转换 `TDatapointTool(ATool)` 取 `Series` 与 `PointIndex`。

### 26 TCoolBar 多带工具栏：带内嵌控件、ShowText 度量与动态重排

- 目录：`demos/26_CoolBarEx`；工程入口：`LCLAdv_26_CoolBar.lpr`；可执行文件 `bin/LCLAdv_26_CoolBar.exe`。
- 控件：TCoolBar、TCoolBand、TToolBar、TToolButton、TPanel、TEdit、TComboBox、TListView、TSpinEdit、TSplitter、TStatusBar、TImageList、TTimer。
- 展示内容：类下载器窗口，顶部 `TCoolBar` 三个 `TCoolBand` 同排——快捷操作承载 `TToolBar`（新建/开始/暂停）、搜索与筛选承载内嵌 `TPanel`（`TEdit + TComboBox + 计数 Label`）、视图承载刷新/重置筛选工具条；左侧面板切换隐藏搜索带、`ShowText`、主题/经典外观、抓手样式与宽度、`FixedOrder`，右侧 `TListView` 按名称与类型过滤 7 条模拟任务；`--state=1..5` 复现五张截图。
- 实测要点：从 LFM 加载的 `TCoolBand.Text` 在窗口创建阶段遇到 `Canvas.HandleAllocated=False`，`TCustomCoolBar.DoFontChanged` 提前退出，`FTextWidth/FTextHeight` 保持为 0，导致带标题与带内控件重叠、文字贴底裁剪；可在 `FormShow` 中先访问 `CoolBar1.Canvas.Handle`，再把 `Font.Height` 减 1 后恢复以触发 `DoFontChanged`，并对每个 Band 执行 `Text := ''` 再写回原值触发 `CalcTextWidth`。`ShowText=True` 时带内绘制顺序为抓手→图标→标题→控件，Band 宽度必须同时容纳标题、图标和控件，且所有可见 Band 宽度与分隔条之和需小于窗体客户宽，否则自动换行。`Band.Visible := False` 会同时隐藏宿主控件并重排其余带；`ShowText := False` 会隐藏带标题和带首图标，带内控件左移；`Themed := False` 切回经典背景；`GrabStyle`（`gsDouble`/`gsGripper` 等）与 `GrabWidth` 立即重绘；`OnChange` 在带布局变化时触发。

### 27 TLvlGraphControl 自动布局依赖图：节点与边样式、选中与高亮

- 目录：`demos/27_LvlGraphEx`；工程入口：`LCLAdv_27_LvlGraph.lpr`；可执行文件 `bin/LCLAdv_27_LvlGraph.exe`。
- 控件：TLvlGraphControl、TLvlGraph、TLvlGraphNode、TLvlGraphEdge、TLvlGraphNodeStyle、TLvlGraphEdgeStyle、TLvlGraphCtrlOptions、TComboBox、TCheckBox、TButton、TMemo、TSplitter、TStatusBar、TTimer。
- 展示内容：13 个节点 / 19 条边组成的“LCL-UI-Lab 发布流水线”无环 DAG，右侧 `TLvlGraphControl` 自动分层；左侧控制台支持重新加载、重新自动布局、高亮关键路径（10 条边）、切换矩形/椭圆/无节点、曲线/直线边、悬停高亮与 `lgoReduceBackEdges`；`--state=1..5` 复现五张截图。
- 实测要点：`TLvlGraphControl` 来自 LazControls 的 `LvlGraphCtrl` 单元，工程必须 requires `LazControls`；节点/边用 `Graph1.Graph.GetNode(Caption, True)` 与 `GetEdge(Source, Target, True)` 创建；节点颜色用 `MakeFPColor(R,G,B)` 并设 `NodeStyle.Coloring := lgncNone`；`NodeStyle` 的 `Shape`（`lgnsRectangle`/`lgnsEllipse`/`lgnsNone`）、`CaptionPosition`（`lgncBottom` 等）、`CaptionScale`、`Width`、四向 `Gap*` 控制节点与标签；`EdgeStyle` 的 `Shape`（`lgesCurved`/`lgesStraight`）、`Color`、`BackColor`、`HighlightColor`、`BackHighlightColor`、`MouseDistMax`、`SplitMode` 控制边。`Options` 是集合，常用 `lgoAutoLayout`、`lgoStraightenGraph`、`lgoMouseSelects`、`lgoHighlightNodeUnderMouse`、`lgoHighlightEdgeNearMouse`、`lgoReduceBackEdges`；修改选项后先 `InvalidateAutoLayout` 再 `AutoLayout` 与 `Invalidate`。`CreateTopologicalLevels` 用 DFS 分层，遇到环会跳过正在路径上的边，导致层级错乱（回边目标甚至落到最左层）；`lgoReduceBackEdges` 只在分层后降低已有回边节点的层级，不能修复 DFS 跳过造成的层级错位，所以自动布局应喂无环 DAG。节点绘制高度由 `Max(InWeight, OutWeight)` 乘以 `PixelPerWeight` 决定，`ScaleNodeDrawSizes` 用 `TxtH*CaptionScale / 最小边权` 作首选像素/权重；把所有 `Edge.Weight := 1.0` 可得到稳定的节点高度。`MarkBackEdges` 会反转回边方向（`Edge.BackEdge` 只读）并用 `BackColor` 绘制。`UpdateScrollBars` 无条件 `ShowScrollBar(Handle, SB_VERT/SB_Horz, True)`，即使内容已放下也会常显滚动条。`NodeUnderMouse` 受 `lgoHighlightNodeUnderMouse` 控制，内部调用 `HighlightConnectedEgdes` 设置 `Edge.Highlighted`；真实 `MouseMove` 会用光标命中重设 `NodeUnderMouse`，程序化截图宜直接设置 `Edge.Highlighted`。LFM 中给 `TComboBox` 写 `Text` 且保持默认 `csDropDown` 会在 `CreateWnd` 触发 `OS Code 6: 句柄无效`，改用 `Style=csDropDownList`、`ItemIndex=0` 并去掉 `Text` 即可。

### 27 TLvlGraphControl auto-layout dependency graph: node and edge styles, selection and highlight

- Folder: `demos/27_LvlGraphEx`; project entry: `LCLAdv_27_LvlGraph.lpr`; executable: `bin/LCLAdv_27_LvlGraph.exe`.
- Controls: TLvlGraphControl, TLvlGraph, TLvlGraphNode, TLvlGraphEdge, TLvlGraphNodeStyle, TLvlGraphEdgeStyle, TLvlGraphCtrlOptions, TComboBox, TCheckBox, TButton, TMemo, TSplitter, TStatusBar, TTimer.
- What it shows: a 13-node / 19-edge acyclic DAG describing the LCL-UI-Lab release pipeline, layered automatically by `TLvlGraphControl`. The left console reloads and re-runs auto layout, highlights the 10-edge critical path, switches rectangle/ellipse/no-node shapes, curved/straight edges, hover highlight and `lgoReduceBackEdges`. `--state=1..5` reproduces the five screenshots.
- Findings: `TLvlGraphControl` lives in LazControls (`LvlGraphCtrl` unit), so the project requires `LazControls`; create nodes and edges with `Graph1.Graph.GetNode(Caption, True)` and `GetEdge(Source, Target, True)`; color nodes with `MakeFPColor(R,G,B)` and set `NodeStyle.Coloring := lgncNone`; `NodeStyle.Shape` (`lgnsRectangle/lgnsEllipse/lgnsNone`), `CaptionPosition` (`lgncBottom` etc.), `CaptionScale`, `Width` and `Gap*` control nodes and captions; `EdgeStyle.Shape` (`lgesCurved/lgesStraight`), `Color`, `BackColor`, `HighlightColor`, `BackHighlightColor`, `MouseDistMax` and `SplitMode` control edges. `Options` is a set: `lgoAutoLayout`, `lgoStraightenGraph`, `lgoMouseSelects`, `lgoHighlightNodeUnderMouse`, `lgoHighlightEdgeNearMouse`, `lgoReduceBackEdges`; after changing options call `InvalidateAutoLayout`, `AutoLayout` and `Invalidate`. `CreateTopologicalLevels` lays out by DFS and skips edges into the current path, so cycles produce unstable levels (a back-edge target may fall into the leftmost level); `lgoReduceBackEdges` only lowers nodes that already have back edges after DFS and cannot repair skipped-cycle artifacts — feed an acyclic DAG. Node draw height is `Max(InWeight, OutWeight)` times `PixelPerWeight`; `ScaleNodeDrawSizes` uses `TxtH*CaptionScale / min edge weight` as preferred pixels-per-weight, and setting all `Edge.Weight := 1.0` gives uniform heights. `MarkBackEdges` reverses back edges (`Edge.BackEdge` is read-only) and paints them with `BackColor`. `UpdateScrollBars` unconditionally calls `ShowScrollBar(Handle, SB_VERT/SB_Horz, True)`, so scrollbars stay visible even when content fits. `NodeUnderMouse` works only with `lgoHighlightNodeUnderMouse` and calls `HighlightConnectedEgdes` to set `Edge.Highlighted`; real `MouseMove` re-resolves `NodeUnderMouse` from the cursor, so programmatic screenshots should set `Edge.Highlighted` directly. Setting `Text` on an LFM `TComboBox` with default `csDropDown` triggers `OS Code 6: invalid handle` during `CreateWnd`; use `Style=csDropDownList`, `ItemIndex=0` and omit `Text`.

### 28 Tool-flow workbench: custom-drawn node canvas, palette drag-drop, inspector and run monitor

- Folder: `demos/28_ToolFlowCanvasEx`; project entry: `LCLAdv_28_ToolFlow.lpr`; executable: `bin/LCLAdv_28_ToolFlow.exe`.
- Controls: TPaintBox (custom canvas with a double-buffered TBitmap), TPanel (drop host), TListBox (lbOwnerDrawFixed + OnDrawItem), TValueListEditor, TListView, TProgressBar, TMemo, TEdit, TSplitter, TStatusBar, TButton, TTimer.
- What it shows: A tool-flow workbench with a toolbar (run/pause/stop/undo/redo/delete/fit/zoom), a custom-drawn 13-tool palette with search filtering and drag or double-click insertion, a custom-drawn node canvas (world-coordinate pan/zoom up to 220%, dot grid, rounded node cards with ports, Bezier edges and arrows, status colors, animated flow dot, rubber-band/multi-select, 12px grid snapping, port-to-port linking, cycle rejection, minimap jump), a `TValueListEditor` inspector (dynamic rows, pick-list candidates, OnValidate checks), a `TListView` run list, a `TMemo` log and a 3-panel status bar. `--state=1..6` reproduces the six screenshots.
- Findings: (1) A credible node editor is achievable with standard LCL side panels plus a `TPaintBox` canvas: `TPaintBox` paints only, so drag/drop events belong to the covering host `TPanel` (`OnDragOver` must set `Accept=True`, `OnDragDrop` receives the coordinates) and coordinates map to world space with `(X - ViewX) / Zoom` plus 12px snapping. (2) An owner-draw `TListBox` needs `Style=lbOwnerDrawFixed` and a fixed `ItemHeight`; store object indexes in `AddObject` as `TObject(PtrInt(i+1))` because 0 is treated as nil; `OnDrawItem` must `FillRect` the background first. (3) `TValueListEditor` serves as a dynamic inspector via `Strings.Values[Key]`, `ItemProps[Key].ReadOnly`, `ItemProps[Key].EditStyle := esPickList` with `OnGetPickList`, and `OnValidate(ACol, ARow, KeyName, KeyValue)` for rejecting invalid values and normalizing cell text (guard re-entry with a flag). `doAutoColResize` expands the key column to the widest key, leaving limited width for values, so keep parameter summaries short. (4) `TPaintBox.OnPaint` should render into a same-sized `TBitmap` and draw it once to eliminate flicker; restore `Brush.Style := bsSolid` after `bsClear` text. (5) Wheel zoom uses `OnMouseWheelUp/Down`, sets `Handled := True`, and converts `Mouse.CursorPos` with `ScreenToClient`. (6) Mouse interaction is a state machine (pan / node drag / rubber-band / port link / minimap) switched in `MouseDown/Move/Up`; hit-test output ports with an 8-11px radius; Ctrl+click toggles multi-selection; rubber-band uses rectangle intersection. (7) Before linking, reject self-links, duplicates and cycles with a BFS reachability test (`PathExists(Tgt, Src)`); run order uses Kahn topological sort. (8) Undo/redo stores snapshots of node properties and edge endpoints; after `ListView.Items.Clear`, clear every node's `RunItem` reference to nil; after rebuilding nodes set `Node.RunItem := nil` again. (9) A `TTimer` advances run progress and drives node borders/progress bars/flow dots in `OnPaint`. (10) Long log lines need `WordWrap=True`, and the ListView status column must be wide enough for "运行 62%" so nothing ellipsizes. (11) For deterministic screenshots, use `--state=N` then `Timer1` (160ms after FormShow) so `FitView` and state setup use the real client size. (12) Do not store complex `TValueListEditor.Strings` in LFM; rebuild rows at runtime. (13) Local variable/method names must not collide with `Active`, `Hint` or `Canvas` inherited/unit identifiers, or FPC reports Duplicate identifier.

### 29 Command palette and notification center: Ctrl+K fuzzy search, custom-drawn candidates and toast queue

- Folder: `demos/29_CommandPaletteEx`; project entry: `LCLAdv_29_CommandPalette.lpr`; executable: `bin/LCLAdv_29_CommandPalette.exe`.
- Controls: TPanel (floating cards), TListView (command cheat sheet + recent runs), TListBox (lbOwnerDrawFixed + OnDrawItem custom rows), TEdit (TextHint + OnKeyDown keyboard navigation), TComboBox (category filter), TProgressBar (toast countdown), TStatusBar, TTimer, TButton, TLabel.
- What it shows: a 1280x800 light workspace with a dark header. The top toolbar has Open Palette, Toast Queue Demo, Category Filter and Reset Workspace; the 300px left panel has an overview card (today runs / available commands / recent commands), a recent-run list and three quick actions; the center holds a 4-column cheat sheet (shortcut / command / category / description) of 29 commands in 6 categories with category filtering and double-click execution; Ctrl+K opens a centered 700x470 palette (dark title bar, search edit, hit count, owner-drawn rows with 4px category strip, bold title, category + hint and right-aligned shortcut, plus a footer hint); a top-right toast card shows accent strip, title, message and countdown progress bar, fed by a queue. `--state=1..6` reproduces the six screenshots.
- Findings: (1) `{$R *.lfm}` MUST be present before `implementation`; if omitted the project still compiles but the form resource is not linked, so the exe creates an empty TForm with no components and no OnCreate, and no exception is raised (screenshot tools report NO_WINDOW). (2) `TPanel` has no `Layout` property (`Layout = tlCenter` belongs to TLabel); putting it on a TPanel raises `EReadError: Unknown property "Layout"`, and after any `.lfm` edit run `lazbuild -B` because incremental builds may not re-embed the resource. (3) `TStatusBar.SimplePanel` defaults to True in LCL and hides `Panels[].Text`; set `SimplePanel = False` explicitly in LFM and place StatusBar before the Align=alClient panel so it keeps the bottom strip. (4) Build the palette from `TPanel + TEdit + owner-draw TListBox`: `TEdit.TextHint` shows the placeholder but Windows hides the cue banner while the edit has focus, so move focus to the list (`SetFocus`) for the empty-query screenshot; `TListBox.Style=lbOwnerDrawFixed` with `ItemHeight=46`, `OnDrawItem` fills the background, draws a 4px category strip, bold title, second-line category + hint and right-aligned shortcut, and switches to a light-blue selection fill. (5) Set `KeyPreview=True` on the form; `OnKeyDown` handles Ctrl+K to toggle the palette and F11; the search edit handles Esc, Up/Down (`ItemIndex` + `SetFocus` + `Invalidate`) and Enter (execute and set `Key := 0`). (6) Ranking uses weighted substring/subsequence scoring across title, category, shortcut, hint and keywords; an empty query lists recent commands first by last-used time. (7) The toast queue stores `title#1message#1color#1autohide` strings in a TStringList, `ShowNextToast` dequeues and displays one, and a 100ms TTimer decrements the progress bar by 2 until zero, then hides and shows the next; demo states stop the timer and pin the progress value. (8) Recent commands are deduplicated and moved to the top, and executing any command refreshes the three overview metrics and the status bar.

### 30 Workflow outline and status editor: multi-select TreeView, in-place rename, state icons and owner-drawn status combo

- Folder: `demos/30_WorkflowOutlineEx`; project entry: `LCLAdv_30_WorkflowOutline.lpr`; executable: `bin/LCLAdv_30_WorkflowOutline.exe`.
- Controls: TTreeView (`OnCreateNodeClass` custom `TOutlineNode`, `MultiSelect` + `MultiSelectStyle`, `RowSelect`, `StateImages` + `StateIndex`, `OnEditing/OnEdited/OnEditingEnd`, `OnSelectionChanged`, `OnKeyDown`, `IsEditing`, `ScrollBars`), TComboBox (`csOwnerDrawFixed` + `ItemHeight=46` + `OnDrawItem` + `OnMeasureItem`), TProgressBar, TPanel, TEdit, TMemo, TStatusBar, TImageList, TTimer, TButton, TLabel, TShape.
- What it shows: a 1280x800 light "workflow outline and status editor": a 68px dark header (title, subtitle, F2/Space badge), a 52px toolbar (Rename F2 / Cycle Status / Mark Done / Expand All / Collapse All / Reset / multi-select hint), four metric cards (11 tasks / 2 running / 2 blocked / 1 done), a left white `TreeOutline` card for the v1.9.0 release pipeline (root + 4 stages + 11 tasks = 16 nodes, four-color state dots, automatic stage/root rollups, multi-select row highlight, in-place editing), a right inspector card (selected name and count, owner-drawn two-line status combo, progress bar and percent, owner edit, status legend, word-wrapped log, footer), a three-panel status bar, an `ImageListState` with four 18x18 dots and a 650ms `TimerState` that opens the in-place editor in state 3.
- Six states: (1) all stages expanded with Implement Lab 30 selected (Running 42%); (2) Ctrl multi-select of 3 cross-stage tasks (Confirm Lab Checklist / Build Windows x64 Package / Archive G Drive and Knowledge Base) with a 3-selected batch hint; (3) F2/Rename opens the in-place editor with the full node text selected and `IsEditing=True` logged; (4) batch Mark Done turns dots green and progress to 100%, raising the completed metric to 4; (5) stages 03/04 collapsed; (6) all stages collapsed to root plus four summary rows. `--state=1..6` reproduces the six screenshots.
- Findings: (1) `TTreeView` and `TComboBox` do not publish `DoubleBuffered` in LCL 4.8; an LFM entry raises `EReadError: Unknown property "DoubleBuffered"` at startup and the real form degrades to a 551x154 error dialog. (2) `TTreeNode.EditText: Boolean` returns whether editing was already active before the call (`tvsIsEditing in FStates`), not whether `BeginEditing` succeeded; the first call always returns False, so check `TreeOutline.IsEditing` after calling it. (3) `TProgressBar` has no `BarColor` in LCL 4.8 (only Style/Smooth/BarShowText and related properties). (4) `DrawText` is unavailable in FPC/RTL; draw owner-drawn text with `Canvas.TextRect(R, X, Y, Text)`. (5) Set `ScrollBars=ssVertical` on TTreeView to remove the always-visible horizontal scrollbar. (6) Set `MemoLog.WordWrap=True` with `ScrollBars=ssVertical`; without wrapping, long log lines are clipped at the right edge. (7) Read multi-selection with `Node.Selected or Node.MultiSelected`; keep stages/root read-only rollups (reject direct status edits when the node has children), only leaf tasks are editable; name the local counter `ChangedCount` to avoid colliding with unit identifiers. (8) Stage/root status rolls up by priority Blocked > Done > Running > Pending, and progress is the average of child tasks. (9) The in-place edit chain is `OnCreateNodeClass` (`NodeClass := TOutlineNode`) -> `OnEditing` (`AllowEdit := Node.Parent <> nil`) -> `OnEdited` (`var S`: Trim, 40-char limit, empty fallback) -> `OnEditingEnd` (refresh inspector). (10) Screenshot capture: `shotwin_clean.py` minimizes and restores the window, which steals focus and commits the editor; use a non-minimizing capture (`ShowWindow(SW_SHOW)` + `SetForegroundWindow`) to photograph the selected editor text.
