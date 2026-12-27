# LCL-UI-Lab

> A Lazarus 4.8 + FPC 3.2.2 (LCL) UI controls research lab: 30 compilable `.lfm + .pas` lab projects and 122 real runtime screenshots documenting advanced controls, properties, events and pitfalls.

Chinese: [README.md](README.md) | English: [README_en.md](README_en.md)

- Project page: <https://zpascal.net/project.html?id=lcl-ui-lab>
- Source: <https://github.com/PassByYou888/LCL-UI-Lab> · Mirror: <https://gitee.com/passbyyou888/lcl-ui-lab>
- Downloads: [zpascal.net project page](https://zpascal.net/project.html?id=lcl-ui-lab) · [GitHub Releases](https://github.com/PassByYou888/LCL-UI-Lab/releases) · [Gitee Releases](https://gitee.com/passbyyou888/lcl-ui-lab/releases)
- Community: [Z-Series co-builder invite](https://zpascal.net/join.html) · [Invitation thread](https://zpascal.net/forum/t/12)

## What It Does

- Gives Lazarus/FPC developers 30 compilable, editable and copyable LCL advanced-control labs.
- Every lab pairs a real `.lfm` form design file with `.pas` event logic and ships 2-6 real runtime screenshots plus measured findings.
- Covers trees, lists and grids; VirtualTreeView and a 50,000-row owner-data list; TAChart charts; file filters; SynEdit highlighting/search/bookmarks/folding; menus and actions; custom drawing; AnchorDocking and drag-and-drop; TTaskDialog and TChartToolset; TCoolBar multi-band toolbars with embedded controls; tool-flow canvas with node palette, custom-drawn graph, inspector and run monitor; command palette with fuzzy search and queued toast notifications; multi-select workflow outline tree with in-place rename and owner-drawn status combo.
- For Lazarus/FPC desktop UI developers and teams who need UI examples that both humans and AI can pick up and maintain.

## Quick Start

```powershell
# 1. Preview the 30 projects managed by PascalMake
pmmake pmmake.pms --dry-run
# 2. Generate or correct .lpi files from pmmake.pms
pmmake pmmake.pms
# 3. Rebuild all 30 labs in Release mode
pmmake pmmake.pms --build --mode=Release --rebuild
# 4. Run a lab and switch its screenshot state
.\bin\LCLAdv_19_TreeCustomDraw.exe --state=1
```

Requires Lazarus 4.8 or newer with SynEdit, LazControls, AnchorDocking, DateTimeCtrls, TAChart and laz.virtualtreeview_package, plus PascalMake.

## Repository Layout

- `demos/` — 30 standalone lab projects (`.lpr`, `.lfm`, `.pas`, pmmake-generated `.lpi`) and `SampleFiles/` for lab 07.
- `docs/screenshots/` — 122 real runtime screenshots.
- `docs/UI_DESIGN.md` — lab method, purpose, click paths and design lessons.
- `docs/EXPERIMENTS.md` — controls, events, properties and pitfalls for all 30 labs.
- `docs/PLATFORM_COMPATIBILITY.md` — verified and unverified platform boundaries.
- `docs/validation/20261228-lcl-font-dpi-fix/` — sampled build-and-run report for the LCL font/DPI fix (43 projects, 33 built, 32 visually reviewed windows) with 32 clean single-window screenshots.
- `source-data/lab-manifest.json` — structured lab and screenshot metadata.
- `pmmake.pms` — single build source of truth for all 30 projects.
- `llms.txt` — compact entry point for large language models.

## Labs at a Glance

- **01 TreeView / ListView / ToolBar / Splitter**: A multi-column explorer skeleton: a category tree filters the list, with column sorting, checkboxes, toolbar and popup menu actions. Controls: TTreeView, TListView, TToolBar, TToolButton, TPopupMenu, TSplitter, TImageList, TStatusBar. Finding: LCL 4.8 TListView has no Groups/TListGroup; OnCompare must flip by SortDirection; setting Checked early in FormShow needs HandleNeeded first. Project: `demos/01_TreeListEx/LCLAdv_01_TreeList.lpr`.
- **02 StringGrid custom draw / ValueListEditor / HeaderControl**: A task board grid: OnDrawCell paints progress bars and status chips, a value list editor changes settings, and header clicks refresh progress. Controls: TStringGrid, TValueListEditor, THeaderControl, TTrackBar, TProgressBar, TTimer. Finding: TValueListEditor must not set ColCount in LFM; adding multiple keys at runtime can raise OS Code 6, so predeclare Strings; do not confuse TTrackBar TickStyle with TickMarks. Project: `demos/02_GridsEx/LCLAdv_02_Grids.lpr`.
- **03 Numeric / date / color / option group controls**: A settings form that exercises numeric, date, color, radio and check group controls through assignment, reading and change events. Controls: TSpinEdit, TFloatSpinEdit, TUpDown, TDateTimePicker, TCalendar, TDateEdit, TColorBox, TColorListBox, TRadioGroup, TCheckGroup. Finding: Date on TDateTimePicker/TDateEdit is public, not published, so assign it in code; multiline TLabel needs AutoSize=False; TUpDown binds an edit via Associate. Project: `demos/03_InputsEx/LCLAdv_03_Inputs.lpr`.
- **04 PageControl / FlowPanel / TabControl + Notebook / ScrollBox + Splitter**: Four layout strategies in one form: pages, an auto-wrapping flow panel, manually synchronized TabControl and Notebook, and a scroll box with splitter. Controls: TPageControl, TTabSheet, TFlowPanel, TDividerBevel, TTabControl, TNotebook, TPage, TScrollBox, TSplitter. Finding: TNotebook uses TPage, not TTabSheet; refresh OnChange explicitly after switching ActivePageIndex; use VertScrollBar.Position to scroll TScrollBox. Project: `demos/04_LayoutEx/LCLAdv_04_Layout.lpr`.
- **05 VirtualTreeView multi-column tree and checkboxes**: Four root groups with three child tasks each demonstrate virtual node data, per-column text, tri-state checkboxes and selection totals. Controls: TLazVirtualStringTree, virtual node data records, checkboxes and lazy child initialization. Finding: Lazarus 4.8 exposes TLazVirtualStringTree rather than TVirtualStringTree; node data must be plain records with CheckType=ctCheckBox; event handlers must include Sender. Project: `demos/05_VSTEx/LCLAdv_05_VST.lpr`.
- **06 TAChart combo chart, pie chart and value labels**: Three operations-chart states: bar-plus-line combo, pie chart with percentage labels, and bars with numeric labels. Controls: TChart, TBarSeries, TLineSeries, TPieSeries, TAxis, TLegend, TChartTitle. Finding: Requires TAChartLazarusPkg with TAGraph/TASeries units; axes, legend and title can be declared in LFM, while series data updates via Clear/Add. Project: `demos/06_ChartEx/LCLAdv_06_Chart.lpr`.
- **07 File browsing and live filter controls**: Demonstrates shell tree and file list synchronization, filter mask switching, and live filtering with three LazControls FilterEdit controls. Controls: TShellTreeView, TShellListView, TFilterComboBox, TListBox, TListFilterEdit, TTreeFilterEdit, TListViewFilterEdit. Finding: TFileListBox construction raised OS Code 6 locally, so a manually filled TListBox replaces it; the sample folder resolves relative to the executable, and showing the runtime path is expected. Project: `demos/07_FileFilterEx/LCLAdv_07_FileFilter.lpr`.
- **08 Core input and display controls**: One page exercises text, masks, combos, checkboxes, radio buttons, progress and dialogs; a second page shows canvas drawing and image display. Controls: TEdit, TMaskEdit, TComboBox, TCheckBox, TRadioButton, TProgressBar, TTrackBar, TStringGrid, TColorDialog, TFontDialog, TOpenDialog, TImage. Finding: TComboBox uses Items.Strings and ItemIndex; TStringGrid suits a read-only parameter table; multi-line TLabel and TImage need AutoSize=False. Project: `demos/08_BasicsEx/LCLAdv_08_Basics.lpr`.
- **09 SynEdit syntax highlighting and read-only pane**: Two side-by-side SynEdit controls: editable Python with line/character stats and a read-only XML pane, exercising highlighters and lifecycle events. Controls: TSynEdit, TSynPythonSyn, TSynXMLSyn, TSynGutterLineNumber, TSynGutterMarks. Finding: Uses the SynEdit package with TSynPythonSyn/TSynXMLSyn; TSynPasSyn.Create raised OS Code 6 locally, while Python/XML highlighters work; ReadOnly=True works. Project: `demos/09_SynEditEx/LCLAdv_09_SynEdit.lpr`.
- **10 Menus, action list and status synchronization**: Uses TActionList to drive the main menu and toolbar: new, open, save and show-log actions share enabled state and history. Controls: TMainMenu, TMenuItem, TActionList, TAction, TToolBar, TSynEdit, TStatusBar. Finding: TAction.Execute updates every subscribed menu item and button; Caption/Hint/Enabled changes apply globally; the log pane shows action dispatch order. Project: `demos/10_MenuActionsEx/LCLAdv_10_MenuActions.lpr`.
- **11 ListView view modes and TreeView navigation**: A document manager switches among report, checklist and large-icon views while keeping the tree and selection synchronized. Controls: TListView (vsReport / vsList / vsIcon / vsSmallIcon), TTreeView, TImageList, TSplitter. Finding: LCL adjusts columns and icon spacing when ViewStyle changes; vsIcon needs a large ImageList; checked state survives view switches. Project: `demos/11_ListViewTreeEx/LCLAdv_11_ListViewTree.lpr`.
- **12 SynEdit search, bookmarks and read-only decorations**: Exercises case-insensitive search, replace-all, bookmark toggling and jumping, plus search highlights on 12 lines of Python. Controls: TSynEdit, TSynSearchEngine, TSynBookmarks, TSynGutterLineNumber. Finding: Configure SearchEngine.Options before searching; TSynBookmarks manages bookmark toggles and jumps; refresh stats after replacement. Project: `demos/12_SynEditAdvEx/LCLAdv_12_SynEditAdv.lpr`.
- **13 ListBox and ListView custom-drawn task panel**: Custom-drawn task list and metric cards: ListBox paints priority bars and progress, while ListView subitems draw status chips. Controls: TListBox (lbOwnerDrawFixed), TListView (vsReport + OnCustomDrawItem / OnCustomDrawSubItem), TPaintBox, TTimer. Finding: FillRect the background before custom painting; set DefaultDraw=False in OnCustomDrawSubItem to draw text yourself; refresh with Invalidate. Project: `demos/13_CustomDrawEx/LCLAdv_13_CustomDraw.lpr`.
- **14 AnchorDocking multi-pane workspace**: An IDE-like three-pane docking layout: tree, property inspector and code editor can take focus, with the active pane shown in the status bar. Controls: TAnchorDockPanel, TAnchorDockPage, four form units (main, tree, properties, editor). Finding: Requires the AnchorDocking package; each dock page lives in its own .lfm/.pas form; pane focus events synchronize status bar and toolbar. Project: `demos/14_AnchorDockEx/LCLAdv_14_AnchorDock.lpr`.
- **15 ListBox and TreeView drag-drop reorder plus real mouse drag**: Three drag-drop cases: reorder todo items, move todo to done, and reparent tree nodes; supports scripted states and real mouse dragging. Controls: TListBox, TTreeView, TDragObject, BeginDrag, OnDragOver, OnDragDrop, MouseDown/MouseMove/MouseUp. Finding: OnDragOver must set Accept; after reparenting update Node.Data and the log; real dragging works best by calling BeginDrag(False) from MouseMove. Project: `demos/15_DragDropEx/LCLAdv_15_DragDrop.lpr`.
- **16 TListView owner-data virtual list with 50,000 rows**: OwnerData mode holds 50,000 alert rows, fetching only visible items and supporting severity filtering, index jump and reverse order. Controls: TListView (OwnerData=True), OnData, OnDataFind, OnDataStateChange, TStatusBar. Finding: Do not call Items.Add with OwnerData=True; OnData maps Item.Index to the data source; use BeginUpdate/EndUpdate and keep TopItem visible after jumping. Project: `demos/16_VirtualListEx/LCLAdv_16_VirtualList.lpr`.
- **17 SynEdit code folding**: JavaScript source exercises folding gutter expand/collapse, FoldAll, single-line folding, line jumps and FoldState readout. Controls: TSynEdit, TSynGutterCodeFolding, TSynJavaScriptSyn, CodeFold API. Finding: CodeFoldAction line indexing showed an off-by-one effect locally; verify the collapsed start line visually; folding gutter requires TSynGutterCodeFolding. Project: `demos/17_SynEditFoldEx/LCLAdv_17_SynEditFold.lpr`.
- **18 SynEdit dual-pane multi-highlighter and independent folding**: Left pane shows an LFM form definition, right pane a unified diff: two highlighters with independent folding containers in one form. Controls: Two TSynMemo controls, TSynLFMSyn, TSynDiffSyn, TSplitter, independent TSynGutterCodeFolding. Finding: TSplitter has no Behavior property in LCL 4.8; each TSynMemo needs its own highlighter and folding gutter to avoid shared fold state. Project: `demos/18_SynEditMultiEx/LCLAdv_18_SynEditMulti.lpr`.
- **19 TreeView advanced custom draw: progress bars, status chips and custom arrows**: Delivery plan tree: overlays progress bars and four-color status chips in cdPostPaint, and replaces default expand arrows with OnCustomDrawArrow. Controls: TTreeView (OnAdvancedCustomDrawItem / OnCustomDrawArrow), TTreeNode.DisplayRect, TStatusBar. Finding: OnCustomDrawItem only fires cdPrePaint, so overlay drawing belongs in OnAdvancedCustomDrawItem at cdPostPaint; avoid naming locals Canvas; TTreeView has no RowHeight; Graphics lacks RGB, so provide a helper. Project: `demos/19_TreeCustomDrawEx/LCLAdv_19_TreeCustomDraw.lpr`.
- **20 TPlotFunctionPanel event-driven function plotting**: Three presets (quadratic, sine sum, damped oscillation) plus an Active-off state: OnCalcPlot samples each pixel while axes, ticks, grid and line width update live. Controls: TPlotFunctionPanel, TPlotXAxis/TPlotYAxis, TTrackBar, TRadioGroup, TCheckBox, TStatusBar. Finding: comes from the `lazplotfunction` package; `OnCalcPlot(const X: TPlotFloat; out Y: TPlotFloat)` is the sampling callback; `XAxis/YAxis` expose `Origin/Interval/Ticks/TickMode/GridInterval/GridColor/LegendFormat`; the title is the object property `Caption.Title`; `Active=False` draws grid only. Project: `demos/20_PlotFunctionEx/LCLAdv_20_PlotFunction.lpr`.
- **21 TPlotExpressionPanel expression parser and parameter plotting**: Editable expression plus a/b/c parameter edits; three presets and a hand-edited expression redraw live. Controls: TPlotExpressionPanel, TFPExpressionParser, TEdit, TRadioGroup, TStatusBar. Finding: `Identifiers.AddFloatVariable` updates parameters at runtime; `fpexprpars` does not register `sin/cos/exp` by default, so register them with `Identifiers.AddFunction('sin', 'F', 'F', @cb)`; invalid expressions raise `EExprParser` during painting and open an exception dialog, so validate first. Project: `demos/21_PlotExpressionEx/LCLAdv_21_PlotExpression.lpr`.
- **22 AnchorDocking manual float and layout persistence**: Builds on Lab 14 to verify `ManualFloat` on the properties panel, `SaveLayoutToConfig`/`LoadLayoutFromConfig` XML persistence, restoring the floating state after reload, redocking and layout reset. Controls: TAnchorDockPanel, TAnchorDockMaster, TXMLConfigStorage, TButton, TStatusBar. Finding: `ManualFloat(AControl)` calls `GetAnchorSite` then `Site.Undock`, producing a top-level `TAnchorDockHostSite` (TCustomForm) window; saving needs both `SaveLayoutToConfig` and `SaveSettingsToConfig` followed by `WriteToDisk`; loading uses `TXMLConfigStorage.Create(File, True)` with `LoadLayoutFromConfig(XMLConfig, True)` and `LoadSettingsFromConfig`; `OnCreateControl` must return the existing live form by Name; redocking uses `ManualDock(GetAnchorSite(Ctl), AnchorDockPanel1, alRight)`; runtime Caption/BorderStyle changes on floating windows are not restored from the layout XML. Project: `demos/22_AnchorFloatPersistEx/LCLAdv_22_AnchorFloat.lpr`.
- **23 LazReport report bands and embedded preview**: A `.lrf` template (title/header/master data/summary bands) bound to a runtime `TBufDataset` renders into an embedded `TfrPreview`; supports 6/8-row refresh, PageWidth/OnePage zoom and HTML export. Controls: TfrReport, TfrBandView, TfrMemoView, TfrDBDataSet, TfrPreview, TBufDataset, TfrHTMExportFilter. Findings: on this machine the first `TfrReport.Create` can raise OS Code 6 during resource initialization, so pre-create and free one instance after `Application.Initialize`; create `TBufDataset.FieldDefs` at runtime instead of streaming from LFM; `TfrPreview.Zoom` is a percentage; design A4 at 794x1123 (96 dpi). Project: `demos/23_LazReportEx/LCLAdv_23_LazReport.lpr`.
- **24 TTaskDialog native task dialogs**: six scenarios cover an information prompt with expanded details and footer, warning with verification checkbox, custom command links with captions plus CommandLinkHint descriptions, a radio button task group, an OnTimer-driven progress bar, and SimpleQuery input. Controls: TTaskDialog, TTaskDialogButtons, TTaskDialogProgressBar, TTaskDialogRadioButtonItem, TTimer, TStatusBar. Findings: the executable must embed a Common Controls v6 manifest (`LCLAdv_24_TaskDialog.manifest/.rc/.res`, included via `{$R ...res}` in `.lpr`); otherwise `TaskDialogIndirect(nil,...)` does not return E_INVALIDARG and LCL silently falls back to its emulated task dialog. In native mode command-link descriptions come from `CommandLinkHint`; `tfExpandedByDefault` is the LCL 4.8 name; `SimpleQuery` forces the emulated dialog by design; `OnButtonClicked` uses `(Sender: TObject; AModalResult: TModalResult; var ACanClose: Boolean)` and `OnTimer` uses `(Sender: TObject; TickCount: Cardinal; var Reset: Boolean)`; `Execute(Handle)` takes a parent window handle. Project: `demos/24_TaskDialogEx/LCLAdv_24_TaskDialog.lpr`.
- **25 TAChart interactive analysis toolset: datapoints, viewport zoom, legend toggle and bitmap export**: 24-hour CPU / memory dual series, a left action panel (overview, locate peak, hide memory, export BMP preview, clear marker), a right `TChart` and a bottom status bar; `TChartToolset` declares `TDataPointClickTool`, `TDataPointHintTool`, `TZoomDragTool` and `TPanDragTool`. Controls: TChart, TLineSeries, TChartToolset, TDataPointClickTool, TDataPointHintTool, TZoomDragTool, TPanDragTool, TImage, TTimer, TStatusBar. Findings: the datapoint click tool must explicitly set `Shift = [ssLeft]`; with the default empty set `OnPointClick` does not fire. Programmatic zoom requires `Chart1.LogicalExtent := DoubleRect(xmin, ymin, xmax, ymax)`; assigning `Axis.Range.Min/Max` does not clip the curves. Hover hints come from `TDataPointHintTool.OnHint`; `TZoomDragTool` uses `Shift=[ssShift, ssLeft]` and `TPanDragTool` uses `[ssCtrl, ssLeft]`; `TChart.SaveToBitmapFile` exports the bitmap for `TImage` preview; `TLineSeries.Active=False` hides a legend series. Project: `demos/25_ChartToolsEx/LCLAdv_25_ChartTools.lpr`.
- **26 TCoolBar multi-band toolbar: embedded toolbar, search panel and view switcher**: A downloader-style main window with three `TCoolBand` items in one row (Quick Actions, Search and Filter, View) hosting a `TToolBar` (new/start/pause), an embedded `TEdit + TComboBox` search panel and a view toolbar; the left panel controls hiding the search band, ShowText, themed/classic look, grabber style/width and fixed order, while the right `TListView` filters 7 mock tasks live. Controls: TCoolBar, TCoolBand, TToolBar, TToolButton, TPanel, TEdit, TComboBox, TListView, TSpinEdit, TSplitter, TStatusBar, TImageList, TTimer. Findings: when `TCoolBand.Text` is streamed from LFM before the `Canvas` handle is allocated, `DoFontChanged` returns early and leaves `FTextWidth/FTextHeight` at 0, which shows up as band captions overlapping embedded controls and clipped at the bottom; in `FormShow`, touch `CoolBar1.Canvas.Handle`, nudge `Font.Height` to trigger `DoFontChanged`, and reassign each band Text to restore layout. With `ShowText=True` the band paints grabber, icon, caption, then control, so band width must fit both caption and control, and the sum of visible band widths must stay below the client width or bands wrap. `Band.Visible=False` hides a band and reflows the rest; `ShowText=False` also hides band header icons; `GrabStyle/GrabWidth/Themed/FixedOrder` all switch at runtime. Project: `demos/26_CoolBarEx/LCLAdv_26_CoolBar.lpr`.

- **27 TLvlGraphControl auto-layout dependency graph: node/edge styles, selection and critical-path highlight**: A 13-node / 19-edge acyclic DAG models the LCL-UI-Lab release pipeline (requirements, selection, knowledge base, LFM design, coding, build, run, screenshot review, docs, publishing and archive) and is layered left-to-right by `TLvlGraphControl`. The left console reloads the graph, re-runs `AutoLayout`, highlights the 10-edge critical path, switches rectangle/ellipse/no-node shapes, curved/straight edges, hover highlight and `lgoReduceBackEdges`, while the status bar and event memo report selection and layout events. Controls: TLvlGraphControl, TLvlGraph, TLvlGraphNode, TLvlGraphEdge, TLvlGraphNodeStyle, TLvlGraphEdgeStyle, TLvlGraphCtrlOptions, TComboBox, TCheckBox, TButton, TMemo, TSplitter, TStatusBar, TTimer. Findings: `TLvlGraphControl` lives in LazControls (`LvlGraphCtrl` unit), so the project requires the `LazControls` package; create nodes/edges with `Graph.GetNode/GetEdge`, color nodes with `MakeFPColor` and keep `NodeStyle.Coloring=lgncNone`; `NodeStyle.Shape` supports `lgnsRectangle/lgnsEllipse/lgnsNone` and `EdgeStyle.Shape` supports `lgesCurved/lgesStraight`; `Options` toggles `lgoAutoLayout/lgoStraightenGraph/lgoMouseSelects/lgoHighlightNodeUnderMouse/lgoHighlightEdgeNearMouse/lgoReduceBackEdges` at runtime; node draw size scales with `Max(InWeight,OutWeight)`, and forcing all `Edge.Weight=1.0` yields uniform heights; `CreateTopologicalLevels` skips cycle-closing edges in DFS, so cyclic graphs produce unstable levels (a back-edge target can land in the leftmost level) — feed an acyclic DAG; `lgoReduceBackEdges` only lowers nodes that already have back edges; `UpdateScrollBars` unconditionally calls `ShowScrollBar(..., True)` so scrollbars stay visible; setting `Text` on an LFM `TComboBox` with default `csDropDown` triggers `OS Code 6: invalid handle` during `CreateWnd` — use `Style=csDropDownList`, `ItemIndex=0` and omit `Text`. Project: `demos/27_LvlGraphEx/LCLAdv_27_LvlGraph.lpr`.

- **28 Tool-flow workbench: custom-drawn node canvas, palette drag-drop, inspector and run monitor**: A 7-node / 8-edge content-production workflow is shown with a custom-drawn 13-tool palette (search filter, drag or double-click to add), a `TPaintBox` canvas (world coordinates with pan/zoom, dot grid, rounded node cards, Bezier edges, status/progress sync, port-to-port linking, rubber-band/multi-select, grid snapping, minimap jump), a `TValueListEditor` inspector, a `TListView` run list, a `TMemo` log and a run/pause/stop/undo/redo toolbar. Controls: TPaintBox, TPanel, TListBox (lbOwnerDrawFixed + OnDrawItem), TValueListEditor, TListView, TProgressBar, TMemo, TEdit, TSplitter, TStatusBar, TButton, TTimer. Findings: `TPaintBox` paints only; bind `OnDragOver/OnDragDrop` on the covering host `TPanel`, set `Accept=True` and convert screen coordinates to world coordinates; `TValueListEditor` works as a dynamic property inspector via `Strings.Values[key]`, `ItemProps[key].ReadOnly/EditStyle`, `OnGetPickList` and `OnValidate` (reject invalid input and normalize the cell text); an owner-draw `TListBox` needs `Style=lbOwnerDrawFixed` and fixed `ItemHeight`, and `AddObject` must store `index+1` because 0 is treated as nil; render `TPaintBox.OnPaint` into a `TBitmap` and draw it once to avoid flicker; wheel zoom handlers (`OnMouseWheelUp/Down`) must set `Handled=True` and map `Mouse.CursorPos` with `ScreenToClient`; run order uses Kahn topological sort and undo/redo uses snapshot stacks. Project: `demos/28_ToolFlowCanvasEx/LCLAdv_28_ToolFlow.lpr`.


- **29 Command palette and notification center: Ctrl+K fuzzy search, custom-drawn candidates and queued toasts**: A tool-flow desktop workspace with a dark header and toolbar (open palette / toast demo / category filter / reset), a left overview panel (today runs / available commands / recent commands), recent list and quick actions, a 4-column command cheat sheet (29 commands in 6 categories, filterable by category, double-click to run), a centered 700x470 Ctrl+K command palette (search edit, hit count, owner-drawn rows with category strip / title / category+hint / shortcut, Up/Down/Enter/Esc keyboard navigation), and a top-right toast card (accent strip, title, message and countdown progress bar, fed by a queue). Controls: TPanel, TListView, TListBox (lbOwnerDrawFixed + OnDrawItem), TEdit (TextHint + OnKeyDown), TComboBox, TProgressBar, TStatusBar, TTimer, TButton, TLabel. Findings: `{$R *.lfm}` must appear before `implementation`; without it the project still compiles but the form resource is not linked, producing an empty form at runtime with no exception. `TPanel` has no `Layout` property (an LFM entry raises Unknown property). `TStatusBar.SimplePanel` defaults to True in LCL, so `Panels[].Text` stays invisible until `SimplePanel = False` is set explicitly in LFM, and the StatusBar must precede the Align=alClient panel. The palette uses `TPanel + TEdit + owner-draw TListBox` (fixed `ItemHeight=46`, invalidate after selection changes); `TEdit.TextHint` hides while the edit has focus, so move focus to the list for the empty-query screenshot; scoring covers title, category, shortcut, hint and keywords with subsequence matching, and an empty query ranks recent commands first; the toast queue stores `title#1message#1color#1autohide` in a TStringList and a TTimer decrements the progress bar, dequeuing the next toast at zero. Project: `demos/29_CommandPaletteEx/LCLAdv_29_CommandPalette.lpr`.


- **30 Workflow outline and status editor: multi-select TreeView, in-place rename, state icons and owner-drawn status combo**: A release-pipeline outline with a dark header and toolbar (Rename F2 / Cycle Status / Mark Done / Expand All / Collapse All / Reset), four metric cards (11 tasks / 2 running / 2 blocked / 1 done), a left `TreeOutline` of 16 nodes (root + 4 stages + 11 tasks) using a custom `TOutlineNode` via `OnCreateNodeClass` (OwnerName / Status / Progress), four-color `StateImages` dots, Ctrl/Shift multi-select, `RowSelect` full-row highlighting and in-place rename via `OnEditing/OnEdited`, and a right inspector with the selected node name and multi-select hint, an owner-drawn 46px status combo (dot + status name + description), progress bar and percentage, owner edit, status legend and word-wrapped log. Stage and root statuses roll up from leaf tasks (Blocked first, then Done, then Running) with average progress; batch status edits refresh the metric cards. Controls: TTreeView (OnCreateNodeClass / OnEditing / OnEdited / OnEditingEnd / OnSelectionChanged / OnKeyDown), TComboBox (csOwnerDrawFixed + OnDrawItem + OnMeasureItem), TProgressBar, TPanel, TEdit, TMemo, TStatusBar, TImageList, TTimer, TButton, TLabel, TShape. Findings: `TTreeView` and `TComboBox` do not publish `DoubleBuffered` in LCL 4.8, so an LFM entry raises `EReadError: Unknown property "DoubleBuffered"` at startup; `TTreeNode.EditText` returns whether editing was already active before the call rather than whether this call succeeded, so check `TreeOutline.IsEditing` afterwards; `TProgressBar` has no `BarColor`; `DrawText` is unavailable in LCL/FPC, so use `Canvas.TextRect`; `TreeOutline.ScrollBars=ssVertical` removes the unnecessary horizontal scrollbar; `MemoLog.WordWrap=True` and `ScrollBars=ssVertical` keep log lines readable; iterate multi-selection with `Node.Selected or Node.MultiSelected`, keep root/stages read-only and roll up their state; `OnEdited` can trim, limit length and fall back to the old name when empty. Project: `demos/30_WorkflowOutlineEx/LCLAdv_30_WorkflowOutline.lpr`.

## Build and Verification

- Windows x64 + Lazarus 4.8 / FPC 3.2.2: `pmmake pmmake.pms --dry-run` prints `projects=30 dproj=0 lpi=30 failed=0 warnings=0`, exit code 0.
- `pmmake pmmake.pms --build --mode=Release --rebuild` prints `builds=30 buildfailed=0`, exit code 0.
- UI compliance: all 30 labs have real `.lfm` files paired with `.pas`; no pure-code standard-control UI.
- Screenshots: 122 JPGs from real runtime windows, reviewed one by one; lab 07 resolves its sample folder relative to the executable.
- DPI / fonts: projects now use PM_V2 and ClearType, validated by a sampled 96 DPI build-and-run pass plus a 125%/150% layout-scaling probe (see `docs/validation/20261228-lcl-font-dpi-fix/`); at 125% layouts fit a 1080p desktop, while at 150% text stays crisp but several 1280x800 forms with large scaled minimum constraints exceed a 1080p work area and need scroll/adaptive layout. A physical high-DPI display and multi-monitor pass still needs a follow-up check. Linux / macOS / Delphi are not verified; see `docs/PLATFORM_COMPATIBILITY.md`.

## License

MIT. See [`LICENSE`](LICENSE). Third-party LCL package notes: [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

## Dependencies

- Build tools: Lazarus 4.8 (with FPC 3.2.2) and PascalMake (`pmmake`, https://github.com/PassByYou888/Z-PasMake ).
- Packages: LCL, LazReport, SynEdit, LazControls, AnchorDocking, DateTimeCtrls, TAChart, laz.virtualtreeview_package and lazplotfunction, all bundled with the Lazarus distribution; this repository does not vendor them.
- Runtime: Windows x64 desktop; Linux/macOS and Delphi are not verified. See `docs/PLATFORM_COMPATIBILITY.md`.
- License and notices: MIT (`LICENSE`); third-party packages in `THIRD_PARTY_NOTICES.md`.

## Technology Systems

- Language and framework: Object Pascal (`{$mode objfpc}`), Lazarus 4.8 LCL, FPC 3.2.2.
- Structure: 30 standalone `.lfm + .pas` labs; `pmmake.pms` is the single source of truth for `.lpi` generation and builds.
- Topics: trees, lists and grids; inputs and layout; virtual tree and owner-data list; charts; files and filters; SynEdit highlighting/search/bookmarks/folding; menus and actions; custom draw; docking; drag and drop; function plotting and expression parsing; TCoolBar multi-band toolbars with embedded controls; tool-flow canvas with node palette, custom-drawn graph, inspector and run monitor; command palette and notification center; workflow outline tree with status inspector.
- Notes: `docs/EXPERIMENTS.md`, `docs/UI_DESIGN.md`, `docs/PLATFORM_COMPATIBILITY.md`.

## Code Statistics

- Source and project files: 36 `.pas`, 30 `.lpr`, 36 `.lfm`, 30 `.lpi`, 1 `.pms`, plus the `.manifest`, `.rc` and `.res` resources for lab 24.
- Lines: about 14700 lines of Pascal code (`.pas` + `.lpr`), about 7700 lines of `.lfm` design files, about 22000 lines of controlled text in total.
- Screenshots: 122 real runtime window JPGs under `docs/screenshots/`.

## Hypothetical AI Regeneration Cost Estimate

- Hypothetical estimate: rebuilding an equivalent set of lab projects and documentation from scratch with AI, including review of 122 screenshots, is a medium-sized effort; actual token usage depends on model and iteration count.
- This is a hypothetical estimate, not an actual incurred cost; the code is not guaranteed to be entirely AI-generated, and no cost commitment is made.

## Demo Screenshots

All 122 screenshots below were captured from real running demos in this repository, grouped by lab, with one line of purpose above each image.

### Lab 01: TreeView / ListView / ToolBar / Splitter

Project: `demos/01_TreeListEx/LCLAdv_01_TreeList.lpr`; launch `bin/LCLAdv_01_TreeList.exe`.

Initial state: category tree, list view, toolbar and status bar (`01_TreeListEx`).

![Initial state: category tree, list view, toolbar and status bar](docs/screenshots/01_TreeList_1.jpg)

Select the UI Controls category and check two rows (`01_TreeListEx`).

![Select the UI Controls category and check two rows](docs/screenshots/01_TreeList_2.jpg)

Select the Network category and sort by status descending (`01_TreeListEx`).

![Select the Network category and sort by status descending](docs/screenshots/01_TreeList_3.jpg)

### Lab 02: StringGrid custom draw / ValueListEditor / HeaderControl

Project: `demos/02_GridsEx/LCLAdv_02_Grids.lpr`; launch `bin/LCLAdv_02_Grids.exe`.

Initial view: 60% threshold, custom-drawn progress bars and value list (`02_GridsEx`).

![Initial view: 60% threshold, custom-drawn progress bars and value list](docs/screenshots/02_Grids_1.jpg)

Raise the threshold to 85% and select the Code Generation row (`02_GridsEx`).

![Raise the threshold to 85% and select the Code Generation row](docs/screenshots/02_Grids_2.jpg)

Switch to Forest theme and Expert mode, with Code Generation completed (`02_GridsEx`).

![Switch to Forest theme and Expert mode, with Code Generation completed](docs/screenshots/02_Grids_3.jpg)

### Lab 03: Numeric / date / color / option group controls

Project: `demos/03_InputsEx/LCLAdv_03_Inputs.lpr`; launch `bin/LCLAdv_03_Inputs.exe`.

Initial view: default numeric, date, color and option values (`03_InputsEx`).

![Initial view: default numeric, date, color and option values](docs/screenshots/03_Inputs_1.jpg)

State 2: quantity 7, amount 80, score 66.50, date 2027-03-08, Expert mode (`03_InputsEx`).

![State 2: quantity 7, amount 80, score 66.50, date 2027-03-08, Expert mode](docs/screenshots/03_Inputs_2.jpg)

State 3: quantity 3, amount 40, score 3.25, date 2026-06-15, Debug mode (`03_InputsEx`).

![State 3: quantity 3, amount 40, score 3.25, date 2026-06-15, Debug mode](docs/screenshots/03_Inputs_3.jpg)

### Lab 04: PageControl / FlowPanel / TabControl + Notebook / ScrollBox + Splitter

Project: `demos/04_LayoutEx/LCLAdv_04_Layout.lpr`; launch `bin/LCLAdv_04_Layout.exe`.

PageControl page 1 with auto-wrapping FlowPanel and divider bevel (`04_LayoutEx`).

![PageControl page 1 with auto-wrapping FlowPanel and divider bevel](docs/screenshots/04_Layout_1.jpg)

Page 2: TabControl and Notebook synchronized to Parameters (`04_LayoutEx`).

![Page 2: TabControl and Notebook synchronized to Parameters](docs/screenshots/04_Layout_2.jpg)

Page 3: resized and scrolled ScrollBox with right-side split panel (`04_LayoutEx`).

![Page 3: resized and scrolled ScrollBox with right-side split panel](docs/screenshots/04_Layout_3.jpg)

### Lab 05: VirtualTreeView multi-column tree and checkboxes

Project: `demos/05_VSTEx/LCLAdv_05_VST.lpr`; launch `bin/LCLAdv_05_VST.exe`.

Initial view: four root nodes with three child nodes each (`05_VSTEx`).

![Initial view: four root nodes with three child nodes each](docs/screenshots/05_VST_1.jpg)

Check three tasks and move focus to the UI Controls Lab node (`05_VSTEx`).

![Check three tasks and move focus to the UI Controls Lab node](docs/screenshots/05_VST_2.jpg)

All 16 nodes checked (`05_VSTEx`).

![All 16 nodes checked](docs/screenshots/05_VST_3.jpg)

### Lab 06: TAChart combo chart, pie chart and value labels

Project: `demos/06_ChartEx/LCLAdv_06_Chart.lpr`; launch `bin/LCLAdv_06_Chart.exe`.

Quarterly trend shown as a bar and line combo chart (`06_ChartEx`).

![Quarterly trend shown as a bar and line combo chart](docs/screenshots/06_Chart_1.jpg)

Pie chart of channel share with percentage labels (`06_ChartEx`).

![Pie chart of channel share with percentage labels](docs/screenshots/06_Chart_2.jpg)

Bar-only chart with numeric value labels (`06_ChartEx`).

![Bar-only chart with numeric value labels](docs/screenshots/06_Chart_3.jpg)

### Lab 07: File browsing and live filter controls

Project: `demos/07_FileFilterEx/LCLAdv_07_FileFilter.lpr`; launch `bin/LCLAdv_07_FileFilter.exe`.

Files and Shell page: directory tree, file list, mask and manual list (`07_FileFilterEx`).

![Files and Shell page: directory tree, file list, mask and manual list](docs/screenshots/07_FileFilter_1.jpg)

LazControls live filter page with Grid / Chart / LCL (`07_FileFilterEx`).

![LazControls live filter page with Grid / Chart / LCL](docs/screenshots/07_FileFilter_2.jpg)

Another live filter condition: Controls / Filter / Laz (`07_FileFilterEx`).

![Another live filter condition: Controls / Filter / Laz](docs/screenshots/07_FileFilter_3.jpg)

### Lab 08: Core input and display controls

Project: `demos/08_BasicsEx/LCLAdv_08_Basics.lpr`; launch `bin/LCLAdv_08_Basics.exe`.

Page 1 initial state: text, mask, combo and readout fields (`08_BasicsEx`).

![Page 1 initial state: text, mask, combo and readout fields](docs/screenshots/08_Basics_1.jpg)

Refresh all readouts after applying state 2 values (`08_BasicsEx`).

![Refresh all readouts after applying state 2 values](docs/screenshots/08_Basics_2.jpg)

Page 2: canvas drawing and image preview (`08_BasicsEx`).

![Page 2: canvas drawing and image preview](docs/screenshots/08_Basics_3.jpg)

### Lab 09: SynEdit syntax highlighting and read-only pane

Project: `demos/09_SynEditEx/LCLAdv_09_SynEdit.lpr`; launch `bin/LCLAdv_09_SynEdit.exe`.

Initial state: highlighted Python and read-only XML (`09_SynEditEx`).

![Initial state: highlighted Python and read-only XML](docs/screenshots/09_SynEdit_1.jpg)

Append a comment and refresh line and character counts (`09_SynEditEx`).

![Append a comment and refresh line and character counts](docs/screenshots/09_SynEdit_2.jpg)

The read-only XML pane receives focus (`09_SynEditEx`).

![The read-only XML pane receives focus](docs/screenshots/09_SynEdit_3.jpg)

### Lab 10: Menus, action list and status synchronization

Project: `demos/10_MenuActionsEx/LCLAdv_10_MenuActions.lpr`; launch `bin/LCLAdv_10_MenuActions.exe`.

State 1: main menu, toolbar, document area and log pane (`10_MenuActionsEx`).

![State 1: main menu, toolbar, document area and log pane](docs/screenshots/10_MenuActions_1.jpg)

Document and history after executing the New action (`10_MenuActionsEx`).

![Document and history after executing the New action](docs/screenshots/10_MenuActions_2.jpg)

Execute Show Log and toggle its state (`10_MenuActionsEx`).

![Execute Show Log and toggle its state](docs/screenshots/10_MenuActions_3.jpg)

### Lab 11: ListView view modes and TreeView navigation

Project: `demos/11_ListViewTreeEx/LCLAdv_11_ListViewTree.lpr`; launch `bin/LCLAdv_11_ListViewTree.exe`.

State 1: report view of the document catalog (`11_ListViewTreeEx`).

![State 1: report view of the document catalog](docs/screenshots/11_ListViewTree_1.jpg)

State 2: data catalog as a checked multi-select list (`11_ListViewTreeEx`).

![State 2: data catalog as a checked multi-select list](docs/screenshots/11_ListViewTree_2.jpg)

State 3: image catalog in large-icon view (`11_ListViewTreeEx`).

![State 3: image catalog in large-icon view](docs/screenshots/11_ListViewTree_3.jpg)

### Lab 12: SynEdit search, bookmarks and read-only decorations

Project: `demos/12_SynEditAdvEx/LCLAdv_12_SynEditAdv.lpr`; launch `bin/LCLAdv_12_SynEditAdv.exe`.

Initial: 12 lines of Python with line-number gutter (`12_SynEditAdvEx`).

![Initial: 12 lines of Python with line-number gutter](docs/screenshots/12_SynEditAdv_1.jpg)

Search for sample and select the first match (`12_SynEditAdvEx`).

![Search for sample and select the first match](docs/screenshots/12_SynEditAdv_2.jpg)

Bookmark jump and highlighted state (`12_SynEditAdvEx`).

![Bookmark jump and highlighted state](docs/screenshots/12_SynEditAdv_3.jpg)

### Lab 13: ListBox and ListView custom-drawn task panel

Project: `demos/13_CustomDrawEx/LCLAdv_13_CustomDraw.lpr`; launch `bin/LCLAdv_13_CustomDraw.exe`.

State 1: custom-drawn task list and metric cards (`13_CustomDrawEx`).

![State 1: custom-drawn task list and metric cards](docs/screenshots/13_CustomDraw_1.jpg)

State 2: select another task and update metrics (`13_CustomDrawEx`).

![State 2: select another task and update metrics](docs/screenshots/13_CustomDraw_2.jpg)

State 3: filter and refresh the list (`13_CustomDrawEx`).

![State 3: filter and refresh the list](docs/screenshots/13_CustomDraw_3.jpg)

### Lab 14: AnchorDocking multi-pane workspace

Project: `demos/14_AnchorDockEx/LCLAdv_14_AnchorDock.lpr`; launch `bin/LCLAdv_14_AnchorDock.exe`.

State 1: three-pane docking with tree, properties and editor (`14_AnchorDockEx`).

![State 1: three-pane docking with tree, properties and editor](docs/screenshots/14_AnchorDock_1.jpg)

State 2: property pane focused and count row highlighted (`14_AnchorDockEx`).

![State 2: property pane focused and count row highlighted](docs/screenshots/14_AnchorDock_2.jpg)

State 3: code editor active and status bar showing the current pane (`14_AnchorDockEx`).

![State 3: code editor active and status bar showing the current pane](docs/screenshots/14_AnchorDock_3.jpg)

### Lab 15: ListBox and TreeView drag-drop reorder plus real mouse drag

Project: `demos/15_DragDropEx/LCLAdv_15_DragDrop.lpr`; launch `bin/LCLAdv_15_DragDrop.exe`.

State 1: initial UI for the three drag-drop cases (`15_DragDropEx`).

![State 1: initial UI for the three drag-drop cases](docs/screenshots/15_DragDrop_1.jpg)

State 2: scripted task reorder and move to Done (`15_DragDropEx`).

![State 2: scripted task reorder and move to Done](docs/screenshots/15_DragDrop_2.jpg)

State 3: reparent the Test group under R&D (`15_DragDropEx`).

![State 3: reparent the Test group under R&D](docs/screenshots/15_DragDrop_3.jpg)

Real mouse drag: all three drag-drop cases succeeded (`15_DragDropEx`).

![Real mouse drag: all three drag-drop cases succeeded](docs/screenshots/15_DragDrop_4_real.jpg)

Real mouse drag with the log scrolled to the top (`15_DragDropEx`).

![Real mouse drag with the log scrolled to the top](docs/screenshots/15_DragDrop_5_real_logtop.jpg)

### Lab 16: TListView owner-data virtual list with 50,000 rows

Project: `demos/16_VirtualListEx/LCLAdv_16_VirtualList.lpr`; launch `bin/LCLAdv_16_VirtualList.exe`.

State 1: initial 50,000-row virtual list (`16_VirtualListEx`).

![State 1: initial 50,000-row virtual list](docs/screenshots/16_VirtualList_1.jpg)

State 2: warnings only, 6,250 rows, row 24 selected (`16_VirtualListEx`).

![State 2: warnings only, 6,250 rows, row 24 selected](docs/screenshots/16_VirtualList_2.jpg)

State 3: jump to index 40000 and select it (`16_VirtualListEx`).

![State 3: jump to index 40000 and select it](docs/screenshots/16_VirtualList_3.jpg)

State 4: reverse order starting at 050000 (`16_VirtualListEx`).

![State 4: reverse order starting at 050000](docs/screenshots/16_VirtualList_4.jpg)

### Lab 17: SynEdit code folding

Project: `demos/17_SynEditFoldEx/LCLAdv_17_SynEditFold.lpr`; launch `bin/LCLAdv_17_SynEditFold.exe`.

State 1: fully expanded with JS folding gutter [-] (`17_SynEditFoldEx`).

![State 1: fully expanded with JS folding gutter [-]](docs/screenshots/17_SynEditFold_1.jpg)

State 2: FoldAll(0), everything folded, FoldState 13 (`17_SynEditFoldEx`).

![State 2: FoldAll(0), everything folded, FoldState 13](docs/screenshots/17_SynEditFold_2.jpg)

State 3: fold line 4 loadConfig, line numbers 4→15 (`17_SynEditFoldEx`).

![State 3: fold line 4 loadConfig, line numbers 4→15](docs/screenshots/17_SynEditFold_3.jpg)

State 4: fold line 17 for block, line numbers 17→24 (`17_SynEditFoldEx`).

![State 4: fold line 17 for block, line numbers 17→24](docs/screenshots/17_SynEditFold_4.jpg)

### Lab 18: SynEdit dual-pane multi-highlighter and independent folding

Project: `demos/18_SynEditMultiEx/LCLAdv_18_SynEditMulti.lpr`; launch `bin/LCLAdv_18_SynEditMulti.exe`.

State 1: LFM and Diff panes expanded with folding gutter visible (`18_SynEditMultiEx`).

![State 1: LFM and Diff panes expanded with folding gutter visible](docs/screenshots/18_SynEditMulti_1.jpg)

State 2: fold line 7 PanelTop in LFM, hiding lines 8-20 (`18_SynEditMultiEx`).

![State 2: fold line 7 PanelTop in LFM, hiding lines 8-20](docs/screenshots/18_SynEditMulti_2.jpg)

State 3: fold line 5 hunk in Diff, hiding lines 6-16 (`18_SynEditMultiEx`).

![State 3: fold line 5 hunk in Diff, hiding lines 6-16](docs/screenshots/18_SynEditMulti_3.jpg)

State 4: fold line 13 in LFM and line 3 in Diff together (`18_SynEditMultiEx`).

![State 4: fold line 13 in LFM and line 3 in Diff together](docs/screenshots/18_SynEditMulti_4.jpg)

### Lab 19: TreeView advanced custom draw: progress bars, status chips and custom arrows

Project: `demos/19_TreeCustomDrawEx/LCLAdv_19_TreeCustomDraw.lpr`; launch `bin/LCLAdv_19_TreeCustomDraw.exe`.

State 1: initial delivery plan tree at 49% with 13 nodes (`19_TreeCustomDrawEx`).

![State 1: initial delivery plan tree at 49% with 13 nodes](docs/screenshots/19_TreeCustomDraw_1.jpg)

State 2: after one advance, root 73% and architecture design 100% (`19_TreeCustomDrawEx`).

![State 2: after one advance, root 73% and architecture design 100%](docs/screenshots/19_TreeCustomDraw_2.jpg)

State 3: all tasks complete at 100% with full progress bars and green chips (`19_TreeCustomDrawEx`).

![State 3: all tasks complete at 100% with full progress bars and green chips](docs/screenshots/19_TreeCustomDraw_3.jpg)

### Lab 20: TPlotFunctionPanel event-driven function plotting

Project: `demos/20_PlotFunctionEx/LCLAdv_20_PlotFunction.lpr`; launch `bin/LCLAdv_20_PlotFunction.exe`.

State 1: quadratic y=0.18x²-2.4x+1 with full grid and axes (`20_PlotFunctionEx`).

![State 1: quadratic y=0.18x²-2.4x+1 with full grid and axes](docs/screenshots/20_PlotFunction_1.jpg)

State 2: sine sum, 4 px line, X [0,12] Y [-6,6] (`20_PlotFunctionEx`).

![State 2: sine sum, 4 px line, X [0,12] Y [-6,6]](docs/screenshots/20_PlotFunction_2.jpg)

State 3: damped oscillation over X [0,24] (`20_PlotFunctionEx`).

![State 3: damped oscillation over X [0,24]](docs/screenshots/20_PlotFunction_3.jpg)

State 4: Active=False, axes and grid only (`20_PlotFunctionEx`).

![State 4: Active=False, axes and grid only](docs/screenshots/20_PlotFunction_4.jpg)

### Lab 21: TPlotExpressionPanel expression parser and parameter plotting

Project: `demos/21_PlotExpressionEx/LCLAdv_21_PlotExpression.lpr`; launch `bin/LCLAdv_21_PlotExpression.exe`.

State 1: quadratic expression, a=0.18 b=-2.4 c=1 (`21_PlotExpressionEx`).

![State 1: quadratic expression, a=0.18 b=-2.4 c=1](docs/screenshots/21_PlotExpression_1.jpg)

State 2: sin/cos combination, a=4.2 b=1.0 c=1.6 (`21_PlotExpressionEx`).

![State 2: sin/cos combination, a=4.2 b=1.0 c=1.6](docs/screenshots/21_PlotExpression_2.jpg)

State 3: exp damped oscillation, a=8 b=0.12 c=1.45 (`21_PlotExpressionEx`).

![State 3: exp damped oscillation, a=8 b=0.12 c=1.45](docs/screenshots/21_PlotExpression_3.jpg)

State 4: hand-edited expression a*x*x/10 - b*sin(c*x) (`21_PlotExpressionEx`).

![State 4: hand-edited expression a*x*x/10 - b*sin(c*x)](docs/screenshots/21_PlotExpression_4.jpg)

### Lab 22: AnchorDocking manual float and layout persistence

Project: `demos/22_AnchorFloatPersistEx/LCLAdv_22_AnchorFloat.lpr`; launch `bin/LCLAdv_22_AnchorFloat.exe`.

State 1: default three-pane docked layout (project tree, code editor, properties) with a cached default layout XML (`22_AnchorFloatPersistEx`).

![State 1: default three-pane docked layout](docs/screenshots/22_AnchorFloat_1.jpg)

State 2: after `ManualFloat(ProjectProps)` the properties panel pops out as an independent floating window; the main form shows two panes (`22_AnchorFloatPersistEx`).

![State 2: properties panel floated with ManualFloat](docs/screenshots/22_AnchorFloat_2.jpg)

The floating properties window in State 2 (title set at runtime to the ManualFloat caption, `22_AnchorFloatPersistEx`).

![State 2 floating properties window](docs/screenshots/22_AnchorFloat_2_float.jpg)

State 3: floating layout saved to `lcl_lab22_layout.xml` via `SaveLayoutToConfig`/`SaveSettingsToConfig` (`22_AnchorFloatPersistEx`).

![State 3: floating layout saved to XML](docs/screenshots/22_AnchorFloat_3.jpg)

The corresponding floating properties window in State 3 (`22_AnchorFloatPersistEx`).

![State 3 floating properties window](docs/screenshots/22_AnchorFloat_3_float.jpg)

State 4: after redocking and loading the layout XML again, the properties panel is restored as floating (IsFloating=True, `22_AnchorFloatPersistEx`).

![State 4: layout loaded from XML and floating restored](docs/screenshots/22_AnchorFloat_4.jpg)

The restored floating properties window in State 4 (caption returns to the control caption, `22_AnchorFloatPersistEx`).

![State 4 restored floating properties window](docs/screenshots/22_AnchorFloat_4_float.jpg)

### Lab 23: LazReport reporting with embedded preview

Project: `demos/23_LazReportEx/LCLAdv_23_LazReport.lpr`; launch `bin/LCLAdv_23_LazReport.exe`; report template `demos/23_LazReportEx/report23.lrf` (the app looks beside the exe first, then falls back to `..\demos\23_LazReportEx\`).

State 1: 6 sample rows loaded into an embedded preview showing title band, column header band, master data band and summary band (`23_LazReportEx`).

![State 1: LazReport embedded preview with 6 rows](docs/screenshots/23_LazReport_1.jpg)

State 2: refreshed to 8 rows and re-rendered with PageWidth zoom (`23_LazReportEx`).

![State 2: refreshed 8 rows with PageWidth zoom](docs/screenshots/23_LazReport_2.jpg)

State 3: `ExportTo` writes HTML to a temp folder and the status bar shows the output path (`23_LazReportEx`).

![State 3: HTML export](docs/screenshots/23_LazReport_3.jpg)

State 4: `OnePage` fit shows the whole report page (`23_LazReportEx`).

![State 4: OnePage fit](docs/screenshots/23_LazReport_4.jpg)

### Lab 24: TTaskDialog native task dialogs

Project: `demos/24_TaskDialogEx/LCLAdv_24_TaskDialog.lpr`; launch `bin/LCLAdv_24_TaskDialog.exe`; the manifest resources `LCLAdv_24_TaskDialog.manifest/.rc/.res` ship with the project so native `TaskDialogIndirect` is available.

State 1: native information prompt with `Title` main instruction, `Text` body, `ExpandedText` details and `FooterText` footer (`--state=1`).

![State 1: native TTaskDialog info prompt with expanded details](docs/screenshots/24_TaskDialog_1.jpg)

State 2: warning icon, Yes/No/Cancel buttons, default No and verification checkbox (`--state=2`).

![State 2: warning with verification checkbox](docs/screenshots/24_TaskDialog_2.jpg)

State 3: custom command links whose second-line descriptions come from `CommandLinkHint` (`--state=3`).

![State 3: custom command links with hints](docs/screenshots/24_TaskDialog_3.jpg)

State 4: radio button task group with the first option selected and verification checkbox pre-checked (`--state=4`).

![State 4: radio task buttons](docs/screenshots/24_TaskDialog_4.jpg)

State 5: `tfShowProgressBar + tfCallbackTimer` progress bar driven by `OnTimer` (`--state=5`).

![State 5: OnTimer-driven progress bar](docs/screenshots/24_TaskDialog_5.jpg)

State 6: `SimpleQuery` uses the emulated LCL task dialog and shows a query edit (`--state=6`).

![State 6: SimpleQuery input](docs/screenshots/24_TaskDialog_6.jpg)

Main window: six scenario buttons, runtime log and status bar (no arguments).

![Main window: six task dialog scenarios and log](docs/screenshots/24_TaskDialog_7.jpg)


### Lab 25: TAChart interactive toolset / viewport zoom / bitmap export

Project: `demos/25_ChartToolsEx/LCLAdv_25_ChartTools.lpr`; executable `bin/LCLAdv_25_ChartTools.exe`.

State 1: 24-hour CPU / memory overview with the `TChartToolset` and both line series ready (`25_ChartToolsEx`, `--state=1`).

![State 1: TAChart overview](docs/screenshots/25_ChartTools_1.jpg)

State 2: CPU peak located; `Chart1.LogicalExtent` zooms to hours 11..19 and 45..95%, with a red diamond at hour 15 / 88% (`--state=2`).

![State 2: CPU peak viewport zoom with red diamond marker](docs/screenshots/25_ChartTools_2.jpg)

State 3: memory series hidden from the legend while the zoomed viewport and selected point remain (`--state=3`).

![State 3: legend series toggle hides the memory curve](docs/screenshots/25_ChartTools_3.jpg)

State 4: `TChart.SaveToBitmapFile` exports `chart25_export.bmp` (880×698) and the left `TImage` shows the preview (`--state=4`).

![State 4: bitmap export and TImage preview](docs/screenshots/25_ChartTools_4.jpg)

State 5: selected point and red diamond marker cleared while the zoomed viewport remains (`--state=5`).

![State 5: clear selected point](docs/screenshots/25_ChartTools_5.jpg)

Real mouse click on the curve peak: `TDataPointClickTool` hits "CPU 利用率(%) 第 15 小时 = 88%" and logs it in the memo and status bar (`tools/realclick25.py`).

![Real mouse click on the curve peak](docs/screenshots/25_ChartTools_6_realclick.jpg)


### Lab 26: TCoolBar multi-band toolbar / embedded search panel / live band reflow

Project: `demos/26_CoolBarEx/LCLAdv_26_CoolBar.lpr`; executable `bin/LCLAdv_26_CoolBar.exe`.

State 1: three `TCoolBand` items in one row — Quick Actions (toolbar), Search and Filter (embedded edit/combo/count), View (refresh/reset filter) — with themed look, `gsDouble` grabber and `ShowText=True` (`--state=1`).

![State 1: three TCoolBar bands in one row](docs/screenshots/26_CoolBar_1.jpg)

State 2: `Band[1].Visible=False` hides the search band and the remaining bands reflow automatically (`--state=2`).

![State 2: search band hidden with automatic reflow](docs/screenshots/26_CoolBar_2.jpg)

State 3: `ShowText=False` hides band captions and header icons so embedded controls shift left (`--state=3`).

![State 3: band captions turned off](docs/screenshots/26_CoolBar_3.jpg)

State 4: classic look (`Themed=False`) with `gsGripper` grabber and `GrabWidth=14` (`--state=4`).

![State 4: classic look and grabber width](docs/screenshots/26_CoolBar_4.jpg)

State 5: type filter set to Video narrows the task list to 2 items with a synchronized count (`--state=5`).

![State 5: Video type filter](docs/screenshots/26_CoolBar_5.jpg)

### Lab 27: TLvlGraphControl auto-layout dependency graph / node and edge styles / critical path

Project: `demos/27_LvlGraphEx/LCLAdv_27_LvlGraph.lpr`; executable `bin/LCLAdv_27_LvlGraph.exe`.

State 1: default 13-node / 19-edge acyclic DAG auto-layered left-to-right, node height scaled by degree (`--state=1`).

![State 1: default DAG auto layout](docs/screenshots/27_LvlGraph_1.jpg)

State 2: programmatic selection of Build with in/out edge statistics in the label and status bar (`--state=2`).

![State 2: Build node selected](docs/screenshots/27_LvlGraph_2.jpg)

State 3: ellipse nodes (`lgnsEllipse`) and straight edges (`lgesStraight`), Review selected (`--state=3`).

![State 3: ellipse nodes and straight edges](docs/screenshots/27_LvlGraph_3.jpg)

State 4: hover on Docs highlights connected incoming/outgoing edges (`--state=4`).

![State 4: hover highlights connected edges](docs/screenshots/27_LvlGraph_4.jpg)

State 5: critical path of 10 edges highlighted with release node Gitee selected (`--state=5`).

![State 5: critical path highlighted](docs/screenshots/27_LvlGraph_5.jpg)

### Lab 28: Tool-flow workbench / custom-drawn node canvas / palette drag-drop / inspector / run monitor

Project: `demos/28_ToolFlowCanvasEx/LCLAdv_28_ToolFlow.lpr`; executable `bin/LCLAdv_28_ToolFlow.exe`.

State 1: default 7-node / 8-edge content-production workflow with LLM Summary selected and the inspector synchronized (`--state=1`).

![State 1: default workflow with LLM Summary selected](docs/screenshots/28_ToolFlow_1.jpg)

State 2: 125% zoom centered on Condition Branch with selection border and scaled node cards (`--state=2`).

![State 2: 125% zoom focused on Condition Branch](docs/screenshots/28_ToolFlow_2.jpg)

State 3: running: Manual Trigger and HTTP Request are done, LLM Summary is at 62%, active edge flow dot and progress bar update together (`--state=3`).

![State 3: running state with progress sync](docs/screenshots/28_ToolFlow_3.jpg)

State 4: finished: all 7 steps completed, Publish Site selected, run list filled and overall progress at 100% (`--state=4`).

![State 4: run completed](docs/screenshots/28_ToolFlow_4.jpg)

State 5: palette search for Notification returns 1 tool; adding Send Notification and connecting Publish Site to it yields 8 nodes / 9 edges (`--state=5`).

![State 5: search and add Send Notification](docs/screenshots/28_ToolFlow_5.jpg)

State 6: Ctrl multi-select of HTTP Request and LLM Summary shows both selection boxes and the multi-select summary inspector (`--state=6`).

![State 6: multi-select nodes and summary inspector](docs/screenshots/28_ToolFlow_6.jpg)



### Lab 29: Command palette and notification center / Ctrl+K fuzzy search / custom-drawn candidates / toast queue

Project: `demos/29_CommandPaletteEx/LCLAdv_29_CommandPalette.lpr`; executable `bin/LCLAdv_29_CommandPalette.exe`.

State 1: the command cheat sheet lists 29 commands in 6 categories with Publish Site selected; overview stats and recent runs are synchronized (`--state=1`).

![State 1: command cheat sheet with Publish Site selected](docs/screenshots/29_CommandPalette_1.jpg)

State 2: Ctrl+K opens the command palette; an empty query lists recent commands first and selects the first item (`--state=2`).

![State 2: empty-query palette with recent commands first](docs/screenshots/29_CommandPalette_2.jpg)

State 3: searching Publish returns 4 commands: Publish Site, Build Package, Sync GitHub and Sync Gitee (`--state=3`).

![State 3: Publish search returns four commands](docs/screenshots/29_CommandPalette_3.jpg)

State 4: searching Run returns 7 commands with the second item Pause Run selected (`--state=4`).

![State 4: Run search with Pause Run selected](docs/screenshots/29_CommandPalette_4.jpg)

State 5: after executing Publish Site a toast appears at the top right with 68% progress while the left stats and recent list refresh (`--state=5`).

![State 5: Publish Site executed with toast visible](docs/screenshots/29_CommandPalette_5.jpg)

State 6: the Run category filter is active, Pause Run has executed and the toast reports 2 more notifications queued (`--state=6`).

![State 6: category filter and queued notifications](docs/screenshots/29_CommandPalette_6.jpg)



### Lab 30: Workflow outline and status editor / multi-select TreeView / in-place rename / owner-drawn status combo

Project: `demos/30_WorkflowOutlineEx/LCLAdv_30_WorkflowOutline.lpr`; executable `bin/LCLAdv_30_WorkflowOutline.exe`.

State 1: all stages expanded with Implement Lab 30 selected; the inspector shows Running 42% (`--state=1`).

![State 1: expanded workflow outline with a running node selected](docs/screenshots/30_WorkflowOutline_1.jpg)

State 2: Ctrl multi-select of 3 cross-stage tasks (Confirm Lab Checklist / Build Windows x64 Package / Archive G Drive and Knowledge Base); the inspector shows 3 selected for batch apply (`--state=2`).

![State 2: cross-stage multi-selection and batch hint](docs/screenshots/30_WorkflowOutline_2.jpg)

State 3: F2 or Rename opens the in-place editor with the full node text selected and the log reports IsEditing=True (`--state=3`).

![State 3: in-place rename editor](docs/screenshots/30_WorkflowOutline_3.jpg)

State 4: 3 selected tasks are marked Done at 100%; the completed metric rises to 4 (`--state=4`).

![State 4: batch mark done at 100%](docs/screenshots/30_WorkflowOutline_4.jpg)

State 5: stages 03 and 04 are collapsed while keeping stage summary rows and four-color status icons (`--state=5`).

![State 5: two stages collapsed with summary rows](docs/screenshots/30_WorkflowOutline_5.jpg)

State 6: all stages collapsed to 4 summary rows; the root shows a read-only rollup of 28% (`--state=6`).

![State 6: all stages collapsed to summaries](docs/screenshots/30_WorkflowOutline_6.jpg)

## About the Author

Lao Zhang (QQ: 600585), GitHub: [PassByYou888](https://github.com/PassByYou888).

This repository records reproducible evidence for advanced Lazarus/FPC LCL controls. Issues and pull requests are welcome; please build and verify locally before use.

