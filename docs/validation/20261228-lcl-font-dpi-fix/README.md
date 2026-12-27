# LCL Font Rendering & DPI Awareness Validation (2026-12-28)

This report records a sampled build-and-run validation after applying a Windows LCL font rendering and DPI-awareness fix across the Z-series Lazarus/FPC UI projects.

- **Date:** 2026-12-28
- **Environment:** Windows x64 desktop at 96 DPI, Lazarus 4.8 + FPC 3.2.2, `lazbuild --build-all`
- **Scope:** 43 sampled UI projects (tools and demos) across a main tool repository, the GitHub mirror and the Gitee mirror
- **Method:** full rebuild, runtime DPI-awareness probe, single-window client-area screenshots, manual visual review

## Result summary

| Metric | Result |
|---|---|
| Sampled UI projects | 43 |
| Built successfully | 33 |
| Build failures (missing local deps) | 10 |
| Visible main window at runtime | 32 |
| DPI awareness = 2 (`PER_MONITOR_AWARE`, `PM_V2`) | 33 |
| Main window visually crisp | 32 |

All 33 projects that built reported DPI awareness 2. Thirty-two opened a normal main window with crisp text and controls, with no fuzzy or bitmap-stretched glyphs. The remaining project opened only its own unrelated bitmap warning dialog. The 96 DPI validation target is fully met.

A follow-up layout-scaling probe at 125% (120 PPI) and 150% (144 PPI) covered five representative forms via the `WM_DPICHANGED` / `AutoAdjustLayout` path; see [`dpi-scaling-layout-validation.md`](dpi-scaling-layout-validation.md). Typography stayed crisp at both scales and the 125% layouts fit a 1080p desktop, while several 1280x800 lab forms with large scaled minimum constraints exceed a 1080p work area at 150% (a screen-fit/layout constraint issue to address separately). A physical high-DPI display pass and multi-monitor move test are still recommended before release.

## Validation sample (part 1 of 2)

| # | Source | Project | Build time | Awareness | Result |
|---:|---|---|---:|---:|---|
| 1 | Tool repo | LCLLab 31_DocTabsEx | 2.9s | 2 | Crisp main window |
| 2 | Tool repo | LCLLab 34_SettingsCenterEx | 2.8s | 2 | Crisp main window |
| 3 | Tool repo | LCLLab 35_DiffReviewEx | 3.6s | 2 | Crisp main window |
| 4 | Tool repo | LCLLab 39_TableStudioEx | 3.4s | 2 | Crisp main window |
| 5 | Tool repo | LCLLab 40_PrintStudioEx | 2.8s | 2 | Crisp main window |
| 6 | Tool repo | LCLLab 43_FieldMapperEx | 3.5s | 2 | Crisp main window |
| 7 | Tool repo | LCLLab 45_ThemeTokenStudio | 3.4s | 2 | Crisp main window |
| 8 | Tool repo | LCLLab 46_IconAssetBrowser | 2.5s | 2 | Crisp main window |
| 9 | Tool repo | zCaption Studio | 38.1s | 2 | Crisp main window |
| 10 | Tool repo | TTS_LF Studio | 32.5s | 2 | Crisp main window |
| 11 | Tool repo | zTTS Kokoro Studio (demo) | 33.2s | 2 | Crisp; service notice is environmental |
| 12 | Tool repo | zTTS Kokoro Presets (demo) | 35.4s | 2 | Crisp; service notice is environmental |
| 13 | GitHub mirror | Z-IconStudio | 3.1s | 2 | Crisp main window |
| 14 | GitHub mirror | Z-AgentChat | 5.3s | 2 | Crisp; duplicate resource cleaned |
| 15 | GitHub mirror | zSDStudio2 | 7.3s | 2 | Crisp main window |
| 16 | GitHub mirror | Z-MediaStudio | 50.8s | 2 | Awareness=2; own bitmap warning on startup |
| 17 | GitHub mirror | LCL-UI-Lab 29_CommandPaletteEx | 2.6s | 2 | Crisp main window |
| 18 | GitHub mirror | LCL-UI-Lab 25_ChartToolsEx | 23.2s | 2 | Crisp main window |
| 19 | Gitee mirror | Z-Snap | 36.5s | 2 | Crisp main window |
| 20 | Gitee mirror | LCL-UI-Lab 30_WorkflowOutlineEx | 2.7s | 2 | Crisp main window |

## Validation sample (part 2 of 2)

| # | Source | Project | Build time | Awareness | Result |
|---:|---|---|---:|---:|---|
| 21 | Tool repo | LCLLab 32_FilterParamEx | 3.5s | 2 | Crisp main window |
| 22 | Tool repo | LCLLab 36_BatchRenameEx | 3.3s | 2 | Crisp main window |
| 23 | Tool repo | LCLLab 37_LogFilterEx | 3.3s | 2 | Crisp main window |
| 24 | Tool repo | LCLLab 38_ApiClientEx | 3.4s | 2 | Crisp main window |
| 25 | Tool repo | LCLLab 41_TransferQueueEx | 3.4s | 2 | Crisp main window |
| 26 | Tool repo | LCLLab 42_ShortcutMapEx | 3.6s | 2 | Crisp main window |
| 27 | Tool repo | LCLLab 44_GanttSchedulerEx | 3.5s | 2 | Crisp main window |
| 28 | Tool repo | LCLLab 47_FontQualityProbe | 3.3s | 2 | Crisp main window |
| 29 | GitHub mirror | LCL-UI-Lab 01_TreeListEx | 3.5s | 2 | Crisp main window |
| 30 | GitHub mirror | LCL-UI-Lab 12_SynEditAdvEx | 4.1s | 2 | Crisp main window |
| 31 | GitHub mirror | LCL-UI-Lab 24_TaskDialogEx | 3.2s | 2 | Crisp; duplicate resource cleaned |
| 32 | Gitee mirror | LCL-UI-Lab 24_TaskDialogEx | 3.4s | 2 | Crisp; duplicate resource cleaned |
| 33 | Gitee mirror | LCL-UI-Lab 27_LvlGraphEx | 3.4s | 2 | Crisp main window |

## What the fix changes

- **`.lpi`:** enable `Scaled=True`, `UseXPManifest=True`, and `<XPManifest><DpiAware Value="True/PM_V2"/>`.
- **`.lpr`:** ensure `{$R *.res}`, `RequireDerivedFormResource := True`, and `Application.Scaled := True`; avoid duplicate resource directives when an explicit `.res` already exists.
- **`.lfm`:** add `Font.Quality = fqCleartypeNatural` to text objects that define `Font.Name` / `Font.Height` and have no explicit `Font.Quality`.

During the sampling, two batch-tool edge cases were found and fixed:

1. A `.lpr` `uses` clause containing a semicolon inside a comment could make the resource directive land inside a comment. The writer now skips comments and strings when locating the end of `uses`; 28 affected `.lpr` files were repaired and rescanned with zero remaining instances.
2. Projects that already referenced an explicit `.res` file received a second `{$R *.res}`, producing a duplicate resource manifest error. The rule now keeps the explicit resource and drops the redundant wildcard directive; Z-MediaStudio, Z-AgentChat and both LCL-UI-Lab 24_TaskDialog copies build again.

## Build failures in the sample (all pre-existing local dependency gaps)

| Project | Reason |
|---|---|
| FFMPEG `_900_FFmpegVsPascalCodec` | Missing FFmpeg x64 object files during link |
| CVTool `_601_CvTool_Overview` | Missing `Z.Core` unit in sample search path |
| Industry `_297_Industry_SpcControl` | Missing `Z.Core` unit |
| Render `_217_PrimitiveLanguage` | Missing `Z.Core` unit |
| Learn `_178_Learn_PageRank` | Missing `Z.Core` unit |
| Chart `_280_Chart_Overview` | Missing `Z.Core` unit |
| NLP `_501_NLP_TextLab` | Missing `Z.NLP.Env` unit |
| Laya `_176_Laya_Triage_LCL` | Missing `Z.Status.Exception_Helper.pas` |
| zTTS-Kokoro `_1601_ZTTS_Kokoro_Presets` | Gitee mirror lacks shared `Z.MemoryRaster` unit |
| TTS-LF `_1502_TTS_LF_Dubbing` | Missing `Z.Core` unit |

These are pre-existing sample-workspace dependency or search-path gaps, not regressions from the `.lpi/.lpr/.lfm` DPI and font-quality changes.

## Selected screenshots

All 32 clean single-window screenshots are under [`screenshots/`](screenshots/). A few representative results:

### FontQualityProbe (five Quality modes x four sizes)

![FontQualityProbe](screenshots/48_LCLLab47_FontQualityProbe.png)

### LCLLab 32 FilterParam

![LCLLab 32 FilterParam](screenshots/41_LCLLab32_FilterParam.png)

### LCLLab 41 TransferQueue

![LCLLab 41 TransferQueue](screenshots/45_LCLLab41_TransferQueue.png)

### LCL-UI-Lab 24 TaskDialog

![LCL-UI-Lab 24 TaskDialog](screenshots/51_G_LCLLab24_TaskDialog.png)

### zCaption Studio

![zCaption Studio](screenshots/05_zCaption_Studio.png)

### Z-AgentChat

![Z-AgentChat](screenshots/23_R_ZAgentChat.png)

## References

- Full UI design lessons and control evidence: [`../../UI_DESIGN.md`](../../UI_DESIGN.md)
- Experiment-by-experiment control notes: [`../../EXPERIMENTS.md`](../../EXPERIMENTS.md)
- Platform boundaries: [`../../PLATFORM_COMPATIBILITY.md`](../../PLATFORM_COMPATIBILITY.md)