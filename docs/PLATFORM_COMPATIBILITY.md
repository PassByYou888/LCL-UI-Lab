# 平台兼容性与验证记录

## 已实测

- 操作系统：Windows x64。
- 工具链：Lazarus 4.8，FPC 3.2.2（Win64）。
- 构建：`pmmake pmmake.pms --dry-run` 发现 30 个 LPI 工程、0 失败；`pmmake pmmake.pms --build --mode=Release --rebuild` 结果 `builds=30 buildfailed=0`。
- 运行截图：30 个实验共 122 张 JPG 均来自本仓库实验程序实际运行窗口；全部逐张目检。
- DPI / 字体：工程统一启用 `UseXPManifest` / `PM_V2`、`Application.Scaled` 与 `Font.Quality = fqCleartypeNatural`；完成 96 DPI 下 43 个工程抽样编译与实跑（33 个编译通过、32 个主窗口目检清晰，全部 awareness=2），详见 `docs/validation/20261228-lcl-font-dpi-fix/`。
- 依赖包：LCL、SynEdit、LazControls、AnchorDocking、DateTimeCtrls、TAChart、LazReport、laz.virtualtreeview_package、lazplotfunction（均为 Lazarus 4.8 自带包；lazplotfunction 需先用 lazbuild 编译该包）；实验 24 另用 `windres` 预编译 Common Controls v6 清单资源，`.manifest/.rc/.res` 随仓库提供；实验 25 依赖 TAChart 的 `TChartToolset` 交互工具（`TDataPointClickTool`/`TDataPointHintTool`/`TZoomDragTool`/`TPanDragTool`），Windows x64 实测通过；实验 26 使用标准 LCL `TCoolBar/TCoolBand`（需注意 LCL 4.8 的 Band 文字度量初始化顺序），Windows x64 实测通过；实验 27 使用 LazControls 的 `TLvlGraphControl`（需引用 `LazControls` 包；含环图自动分层不稳定，示例采用无环 DAG），Windows x64 实测通过；实验 28 只用标准 LCL 控件（`TPaintBox` 自绘画布 + `TListBox` owner-draw + `TValueListEditor` + `TListView` + `TProgressBar` + `TMemo` + `TTimer`），无额外包依赖，Windows x64 实测通过；实验 29 只用标准 LCL 控件（`TPanel` 浮层 + 自绘 `TListBox` 命令候选 + `TEdit.TextHint` + `TListView` + `TProgressBar` 通知倒计时 + `TTimer` + `TStatusBar`），无额外包依赖，Windows x64 实测通过；实验 30 只用标准 LCL 控件（`TTreeView` 自定义节点类与多选 + `StateImages` + `csOwnerDrawFixed` 的 `TComboBox` + `TProgressBar` + `TMemo` + `TStatusBar`），无额外包依赖，Windows x64 实测通过；Linux/macOS 未验证。

## 未验证

- Linux / macOS / FreeBSD：本实验室使用 LCL 原生控件，但部分实验依赖 Windows 风格的 Shell 控件与本地文件对话框行为；未在非 Windows 平台编译与运行，不宣称跨平台已验证。
- Delphi：源码使用 `{$mode objfpc}` 与 Lazarus 专用包（如 `Laz.VirtualTrees`、LazControls），不面向 Delphi 编译。
- 高 DPI 缩放（125% / 150%）：已用 `WM_DPICHANGED` 探针验证 5 个代表性窗体的布局缩放路径（96 DPI 宿主；125% 适配 1080p，150% 字体清晰但 1280x800 固定大窗体因缩放后的最小约束超过 1080p 工作区）；物理高 DPI 显示器实机与多显示器移动窗口回归仍待专项复验。

