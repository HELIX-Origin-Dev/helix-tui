<p align="center">
  <img src="https://raw.githubusercontent.com/HELIX-Origin-Dev/HELIX-TUI/main/.github/branding/banners/readme-banner-1280x320-dark.png" alt="HELIX TUI Banner" width="100%" />
</p>

# HELIX TUI

<p>
  <a href="https://github.com/HELIX-Origin-Dev/HELIX-TUI/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/HELIX-TUI/ci.yml?branch=main&amp;label=CI&amp;style=plastic&amp;labelColor=090b12" alt="CI" height="22" /></a>
  <a href="https://helix-tui.helix-origin.club/"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/HELIX-TUI/pages.yml?branch=main&amp;label=Docs&amp;style=plastic&amp;labelColor=090b12" alt="Docs" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/HELIX-TUI/releases"><img src="https://img.shields.io/github/v/release/HELIX-Origin-Dev/HELIX-TUI?display_name=tag&amp;label=Release&amp;style=plastic&amp;labelColor=090b12&amp;color=f43f5e" alt="Release" height="22" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-38bdf8?style=plastic&amp;labelColor=090b12" alt="License: MIT" height="22" /></a>
</p>

**HELIX TUI** is the reusable, multi-language three-pane terminal UI engine for PowerShell 5.1/7+, Node.js (ESM), and POSIX Bash scripts: import the package once for your runtime, then call its frame, input, and loop helpers directly.

The frame is the proven three-pane layout — actions list (left), details & status (right), retained console output (bottom full-width), plus a 53px-style bottom key bar in console terms — with Unicode or ASCII glyphs, size-stable redraws, and content-only row updates between full draws.

![HELIX TUI three-pane preview](https://raw.githubusercontent.com/HELIX-Origin-Dev/HELIX-TUI/main/assets/tui-preview.png)

## Packages

- **PowerShell 5.x** — `powershell/HelixTui` module for Windows PowerShell 5.1.
- **PowerShell 7.x** — the same module targets PowerShell 7+ (`pwsh`); one codebase, dual-host tested by the smoke test.
- **Node.js (ESM, zero dependencies)** — `node/` (`@helix-origin-dev/helix-tui`) provides pure theme/glyph helpers, CSI+SS3 key decoding, ring-buffer/cursor/prompt state helpers, exact `W×H` `renderThreePane()` frame composition, and the `runThreePaneApp()` terminal lifecycle runner.
- **POSIX Bash 4+** — `bash/helix-tui.sh` provides sourceable Unicode/ASCII box drawing, exact-width title/hint/KV rows, alternate-screen helpers, and `tui_read_key` input decoding for Linux and macOS shell scripts.
- Additional GitHub Packages ecosystems (Ruby/RubyGems, Java via Maven/Gradle, .NET via NuGet, Docker/OCI via ghcr.io) are reserved for future releases as registry support allows.

Versioning: HELIX TUI is at **0.1.0** (initial release shipped after testing in a real PowerShell script) — no version bumps on assumption; versions change only at actual releases.

## Usage (PowerShell)

```powershell
Import-Module .\powershell\HelixTui\HelixTui.psd1 -Force

Add-TuiConsoleLine 'My app started.'
while ($true) {
    $null = Draw-ThreePane -Key 'main' -Title 'My App' -LeftTitle 'ACTIONS' `
        -LeftLines @('> One', '  Two') -DetailLines @('Details go here.') `
        -BottomLeft '[Enter] Run  [Q] Quit' -BottomRight 'Ready'
    $key = Read-TuiKey
    if ($key.Key -eq [ConsoleKey]::Q) { break }
    if ($key.Key -eq [ConsoleKey]::Enter) {
        if (Read-TuiConfirmation -Prompt 'Run it?') { Add-TuiConsoleLine 'Ran.' }
        Reset-TuiFrame
    }
}
```

See `examples/ThreePane-Demo.ps1` for a complete runnable loop (arrow-key selection, confirmation dialog, console pane).

## Configuration

Import the module, then configure it for your app — every key is optional and the engine reads the live config on every draw:

- `Set-HelixTuiConfig` sets keys in code: `-GlyphMode Auto|Utf8|Oem|Ascii`, `-ListRatio` (0.1–0.9, default 0.38), `-MarginX`, `-MinWidth`/`-MinHeight`, `-DetailTitle`, `-ConsoleTitle`, `-LeftBorderColor`/`-DetailBorderColor` (console color names), `-ConsoleHistoryMax`, `-ConsolePlaceholder`.
- `Get-HelixTuiConfig` returns the current effective settings; `Reset-HelixTuiConfig` restores defaults.
- `Import-HelixTuiConfig -Path .\config.json` loads the same keys from a JSON file (unknown keys warn and are ignored).
- **Entries:** the TUI's list/selection/detail content is data, not hard-coded — supply items (hashtables/objects with `Label` required, plus optional `Id`, `Detail`, and an `Action` scriptblock) via `Set-HelixTuiConfig -Items $items`, JSON `Items` (Id/Label/Detail), or `Invoke-HelixTui -Items $items` directly. `Invoke-HelixTui` then owns the loop: it renders the panes from your entries, handles Up/Down/Home/End/Enter/Q, shows the selected item's Detail, invokes its Action on Enter (returned strings go to the console pane), and returns the last selected item on exit. See `examples/ThreePane-Demo.ps1`.

## Exported surface

- **Frame:** `Draw-ThreePane`, `Add-TuiConsoleLine`, `Reset-TuiFrame`, `Get-TuiGeometry`, `Get-TuiSize`, `Wrap-TextLines`, `Write-FrameBox`, `Write-TitleBar`, `Write-BottomBar`, `Format-ProgressLines`, and supporting row/box helpers.
- **Controls:** `Read-TuiKey`, `Read-TuiConfirmation`, `Read-TuiTextInput`, `Invoke-TuiMultiSelectList`, `Show-FolderPickerDialog`, `Get-TuiRightText`.
- **Theme:** `Get-TuiGlyphs`, `Get-ConsoleDimensions`, `Write-TuiHeader`, `Write-TuiFooter`, panel row writers, `Get-RiskColor`.

## Usage (Node.js)

```js
import { S, appendOutput, createTuiState, renderThreePane, runThreePaneApp } from '@helix-origin-dev/helix-tui';

let state = appendOutput(createTuiState(), ['My app started.']);
runThreePaneApp({
  render: (w, h) => renderThreePane({ titleLeft: 'My App', titleRight: 'ready', actions: [{ key: '1', label: 'Run' }], cursor: state.cursor, detailRows: [{ label: 'State', value: 'ok', style: S.ok }], outputLines: state.output.lines, outputScroll: state.output.scroll, hintText: '[Enter] Run  [Q] Quit' }, w, h),
  onKey: (ev, ctrl) => { if (ev.type === 'char' && ev.value === 'q') ctrl.exit(0); },
});
```

See `node/examples/three-pane-demo.mjs` for a complete runnable example.

## Usage (Bash)

```bash
. ./bash/helix-tui.sh
tui_init_glyphs unicode
tui_title_bar "My App" "ready" 60
tui_box_top "ACTIONS" 60 "$TUI_ACCENT"
tui_box_row "${TUI_PTR} [1] Run" 60 "$TUI_ACCENT" "$TUI_TEXT"
tui_box_bottom 60 "$TUI_ACCENT"
tui_hint_bar "[Up/Dn] Move  [Enter] Run  [Q] Quit" 60
```

## Verify

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\Smoke.ps1
```

```bash
node --test node/tests/*.test.mjs
bash tests/smoke-bash.sh
```

The smoke tests run non-interactively across PowerShell 5.1/7+, Node.js 20+ (Windows/macOS/Linux), and Bash (Linux/macOS).

## Origin

The engine (`powershell/HelixTui/Engine/Theme.psm1`, `Frame.psm1`, `Controls.psm1`) is preserved verbatim from the HELIX PowerShell tools' shared three-pane UI; the Frame module was byte-identical across windows-utility-manager, windows-cfa-manager, and windows-mklink-tui.

## License

MIT — see `LICENSE`.
