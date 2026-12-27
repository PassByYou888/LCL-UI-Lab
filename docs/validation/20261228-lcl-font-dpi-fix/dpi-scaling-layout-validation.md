# LCL 125% / 150% DPI Layout Scaling Validation (2026-12-28)

This supplement checks the layout-scaling path used by LCL on Windows when the effective DPI changes from 96 to 120 (125% scaling) or 144 (150% scaling).

## Method and boundary

- **Host desktop:** 1920x1080 at 96 DPI.
- **Probe build:** five representative LCL forms were copied into a temporary validation folder, rebuilt with `lazbuild --build-all`, and given a `--ppi=96|120|144` switch.
- **What the probe does:** after the form is shown, it sends `WM_DPICHANGED` (`$02E0`) with the requested DPI (120 or 144). This calls the same `TCustomForm.WMDPIChanged` -> `AutoAdjustLayout(lapAutoAdjustForDPI, ...)` path that LCL uses when Windows changes the monitor DPI.
- **Capture:** `PrintWindow` captures only the target window's client area (single-window screenshots, no desktop/taskbar).
- **Boundary:** the host desktop itself stays at 96 DPI, so this validates LCL layout scaling, font-size/padding scaling, clipping and control placement. It does not replace a final visual check on a physical 125% / 150% display, where Windows/GDI rasterize glyphs at the real monitor DPI. Because all probed binaries have PM_V2 manifest awareness=2, the real display path uses the same layout-scaling code checked here.

## Sample results

- **31 DocTabsEx:** 1280x800 -> 1600x1000 at 125% -> 1920x1140 at 150%. 125% fits 1080p with all controls visible; 150% scales cleanly but `MinHeight=760` scales to 1140, exceeding a 1080p work area and preventing shrink-to-fit.
- **40 PrintStudioEx:** 1280x800 -> 1600x1000 -> 1920x1140. 125% full layout visible; 150% bottom hint is clipped and the window exceeds a 1080p work area.
- **41 TransferQueueEx:** 1280x800 -> 1600x1000 -> 1920x1140. 125% full layout visible; 150% bottom hint is clipped and the window exceeds a 1080p work area.
- **46 IconAssetBrowser:** 1280x800 -> 1600x1000 -> 1920x1140. 125% shows all 5 tile rows and the status bar; 150% last tile row bottom is clipped by the status bar because the window cannot shrink below 1140.
- **47 FontQualityProbe:** 960x470 -> 1200x588 -> 1440x705. Fits 1920x1080 at both 125% and 150%; text crisp, no clipping.

**Text rendering:** in all five simulated 125% / 150% captures the typography remains sharp with no bitmap-stretched blur, matching the PM_V2 / `Application.Scaled` fix.

**Layout finding:** the overflow seen in forms 1-4 at 150% on a 1080p desktop is not a font/DPI-manifest failure. Those forms use a 1280x800 design and declare large `Constraints.MinWidth` / `Constraints.MinHeight`; LCL scales those constraints together with the form, so at 150% the minimum height becomes 1140 physical pixels, larger than a 1920x1080 work area. At 125% the same forms become 1600x1000 and fit a 1080p desktop. Forms with smaller design size (form 5) fit at both scales.

## Recommendations

1. Keep the mandatory PM_V2 manifest, `Application.Scaled := True` and `Font.Quality = fqCleartypeNatural` settings; they make glyphs crisp at high DPI.
2. For forms that must run on 1920x1080 at 125%: keep the designed client size within roughly 1536x864 logical pixels, or make the form resizable/maximizable with anchored or scrollable content.
3. For forms that must run on 1920x1080 at 150%: the usable logical area is 1280x720. Do not leave minimum constraints above that logical size; add scrolling or adaptive layout for 1280x800/1600x1000 fixed layouts.
4. Keep `Constraints.MinWidth` / `MinHeight` aligned with the smallest supported target, and re-check them after LCL's `AutoAdjustLayout` scaling.
5. A physical 125% / 150% display pass is still recommended before a release that explicitly targets high-DPI monitors; multi-monitor moving-window tests are also still open.

## Static size audit

A read-only scan of 3,439 parseable `.lfm` forms across the tool repository and the two mirrors found:

| Root | Forms parsed | Designed size exceeds 1920x1080 at 125% | Designed size exceeds 1920x1080 at 150% |
|---|---:|---:|---:|
| Tool repository | 730 | 386 | 647 |
| GitHub mirror | 1,601 | 695 | 1,006 |
| Gitee mirror | 1,108 | 686 | 971 |
| **Total** | **3,439** | **1,767** | **2,624** |

This is not a defect count: whether a form actually overflows depends on runtime window state (maximized, resizable, scrollable). It is a priority list for high-DPI layout review. Many large fixed forms in the tool repository are 1600x1000, which already becomes 2000x1250 at 125%.

## Evidence screenshots

### FontQualityProbe at 125% (1200x588)

![FontQualityProbe 125%](screenshots/dpi_scaling/lab47_fontprobe_125.png)

### FontQualityProbe at 150% (1440x705)

![FontQualityProbe 150%](screenshots/dpi_scaling/lab47_fontprobe_150.png)

### TransferQueue at 125% (1600x1000, fits 1080p)

![TransferQueue 125%](screenshots/dpi_scaling/lab41_transfer_125.png)

### TransferQueue at 150% (1920x1140, exceeds 1080p work area)

![TransferQueue 150%](screenshots/dpi_scaling/lab41_transfer_150.png)
## Work-area fit pilot (2026-12-28 follow-up)

Two forms were updated as a targeted pilot for the 150% overflow finding:

- **Helper:** a persistent `Application.OnIdle` check compares the form size with `Screen.WorkAreaWidth` / `Screen.WorkAreaHeight`. If the form exceeds the work area, it clears any scaled `Constraints.MinWidth` / `MinHeight` larger than the work area, enables `AutoScroll`, then clamps the window to the work area.
- **Forms:** `40_PrintStudioEx` and `46_IconAssetBrowser` (`.lfm` minimum height 760 -> 600 design px; main program adds the helper; both rebuilt with `lazbuild --build-all`).
- **Result at simulated 150%:** both settle at a 1903x1032 client area inside the 1920x1032 work area. Top view is readable; after scrolling to the bottom, the lower-right hint/status bar (40) and the fifth tile row/status bar (46) are fully reachable with crisp text.
- **Caution:** `31_DocTabsEx` and `41_TransferQueueEx` have bottom-anchored sidebar labels; height clamping makes those labels move up and overlap nearby content. Form `AutoScroll` alone does not fix anchor collisions, so those two forms were restored and need per-form layout changes. Do not apply this helper blindly to every fixed form.

### PrintStudio at 150% (top, 1903x1032)

![PrintStudio 150% top](screenshots/dpi_scaling/lab40_print_150_top.png)

### PrintStudio at 150% (scrolled bottom)

![PrintStudio 150% bottom](screenshots/dpi_scaling/lab40_print_150_bottom.png)

### IconAssetBrowser at 150% (top, 1903x1032)

![IconAssetBrowser 150% top](screenshots/dpi_scaling/lab46_icons_150_top.png)

### IconAssetBrowser at 150% (scrolled bottom)

![IconAssetBrowser 150% bottom](screenshots/dpi_scaling/lab46_icons_150_bottom.png)
