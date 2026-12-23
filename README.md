<p align="center">
  <img src="https://raw.githubusercontent.com/HELIX-Origin-Dev/helix-tui/main/.github/branding/banners/readme-banner-1280x320-dark.png" alt="HELIX TUI Banner" width="100%" />
</p>

# HELIX TUI

<p>
  <a href="https://github.com/HELIX-Origin-Dev/helix-tui/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/helix-tui/ci.yml?branch=main&amp;label=CI&amp;style=plastic&amp;labelColor=090b12" alt="CI" height="22" /></a>
  <a href="https://helix-tui.helix-origin.club/"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/helix-tui/pages.yml?branch=main&amp;label=Docs&amp;style=plastic&amp;labelColor=090b12" alt="Docs" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/helix-tui/releases"><img src="https://img.shields.io/github/v/release/HELIX-Origin-Dev/helix-tui?display_name=tag&amp;label=Release&amp;style=plastic&amp;labelColor=090b12&amp;color=f43f5e" alt="Release" height="22" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-38bdf8?style=plastic&amp;labelColor=090b12" alt="License: MIT" height="22" /></a>
</p>

> [!WARNING]
> **Work in progress (WIP).** HELIX TUI is under active development and not yet released: the PowerShell module is scaffolded and smoke-tested, but APIs may change and the Node and other-ecosystem packages do not exist yet — don't depend on it in production scripts yet.

**HELIX TUI** is the reusable three-pane terminal UI engine from the HELIX PowerShell tools, packaged so any PowerShell script can embed it: install/import the module once, then call its functions directly from your own loop.

The frame is the proven three-pane layout — actions list (left), details & status (right), retained console output (bottom full-width), plus a 53px-style bottom key bar in console terms — with Unicode or ASCII glyphs, size-stable redraws, and content-only row updates between full draws.

![HELIX TUI three-pane preview](https://raw.githubusercontent.com/HELIX-Origin-Dev/helix-tui/main/assets/tui-preview.png)

## Packages

- **PowerShell 5.x** — `powershell/HelixTui` module for Windows PowerShell 5.1.
- **PowerShell 7.x** — the same module targets PowerShell 7+ (`pwsh`); one codebase, dual-host tested by the smoke test.
- **Node** — reserved for a future release (not in 0.1.0): will publish to GitHub Packages for npm users and be more advanced than the PowerShell ones because Node can do far more with a TUI.
- Additional GitHub Packages ecosystems (Ruby/RubyGems, Java via Maven/Gradle, .NET via NuGet, Docker/OCI via ghcr.io) are likewise reserved for future releases as registry support allows.

Versioning: HELIX TUI stays at **0.1.0** until its initial release actually exists — no version bumps on assumption. The initial release is gated on the maintainer testing the module in a real PowerShell script.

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

## Verify

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\Smoke.ps1
```

The smoke test imports the module, checks the exported surface and geometry math, and parses the demo — non-interactively, under Windows PowerShell 5.1 and pwsh 7+.

## Origin

The engine (`powershell/HelixTui/Engine/Theme.psm1`, `Frame.psm1`, `Controls.psm1`) is preserved verbatim from the HELIX PowerShell tools' shared three-pane UI; the Frame module was byte-identical across windows-utility-manager, windows-cfa-manager, and windows-mklink-tui.

## License

MIT — see `LICENSE`.
