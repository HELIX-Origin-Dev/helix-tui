# 🗺️ HELIX TUI — Project Roadmap

Reusable, multi-language three-pane terminal UI engine providing a shared frame, input, and loop contract across PowerShell 5.1/7+, Node.js (ESM), and POSIX Bash 4+.

## 📊 Status At A Glance

| Area | Current State | Notes |
| --- | --- | --- |
| Version | `0.2.0` (preparing) | Previous published release: `v0.1.0` |
| PowerShell Engine | Live (`powershell/HelixTui`) | Dual-host PowerShell 5.1 and `pwsh` 7+ |
| Node.js Engine | Live in-tree (`node/`) | Zero-dependency ESM (`@helix-origin-dev/helix-tui`) |
| POSIX Bash Engine | Live in-tree (`bash/helix-tui.sh`) | Bash 4+ sourceable helper library |
| CI Status | Green (7/7 jobs) | Windows, Linux, and macOS coverage |
| Release Channel | `-rc.N` → Stable | Automated `pre-release.yml` (`:17`) and `release.yml` (`:47`) |

## 🧱 Multi-Language Architecture

```mermaid
flowchart LR
  Contract["Three-Pane Design Contract"] --> PS["PowerShell Module (powershell/HelixTui)"]
  Contract --> Node["Node.js ESM (node/)"]
  Contract --> Bash["POSIX Bash (bash/helix-tui.sh)"]
  PS --> CI["Cross-OS CI (7/7 Jobs)"]
  Node --> CI
  Bash --> CI
  CI --> Pre["Pre-Release (-rc.N)"]
  Pre --> Rel["Stable Release (vX.Y.Z)"]
```

## ✅ Live Shipped & In-Tree Capabilities

- **PowerShell 5.1 & 7+ Module (`powershell/HelixTui`):**
  - Preserved three-pane layout (`ACTIONS`, `DETAILS & STATUS`, `CONSOLE`, and bottom hint bar) with glyph-aware rendering (`Auto`, `Utf8`, `Oem`, `Ascii`).
  - Full live configuration via `Get-HelixTuiConfig`, `Set-HelixTuiConfig`, `Reset-HelixTuiConfig`, and `Import-HelixTuiConfig`.
  - Data-driven runner (`Invoke-HelixTui`) with confirmation, text-input, folder-picker, and multi-select controls plus `ThreePane-Demo.ps1` and `Robocopy-Tui.ps1` examples.
  - Runtime audit fixes for classic conhost VT enablement (graceful degrade and mode restore), Ctrl+C clean quit semantics, VT escape-sequence coalescing for arrow keys, clamped cursor positioning, and UTF-8 BOM safety for PowerShell 5.1.
- **Node.js ESM Package (`node/` → `@helix-origin-dev/helix-tui`):**
  - Zero-dependency ESM engine with `rounded`, `square`, and `ascii` glyph themes and visible-width row helpers.
  - CSI+SS3 key decoding with split-escape holding and pure ring-buffer, cursor, and prompt state helpers.
  - Exact `W×H` `renderThreePane()` frame composer, `runThreePaneApp()` terminal lifecycle runner, and runnable `node/examples/three-pane-demo.mjs`.
- **POSIX Bash Library (`bash/helix-tui.sh`):**
  - Sourceable Bash 4+ helpers for Unicode/ASCII box drawing, exact-width title/hint/KV rows, alternate-screen control, and `tui_read_key`.
- **CI, Docs & Release Automation:**
  - Cross-OS CI matrix validating PowerShell 5.1, `pwsh` 7+, Node.js 22 (Windows/Linux/macOS), and Bash (Linux/macOS).
  - Portal documentation site covering user usage, developer architecture, and examples.

## 🚀 Planned Milestones & Features

| Milestone | Target | Status | Scope |
| --- | --- | --- | --- |
| Multi-Language Release | `v0.2.0` | Preparing | Tag `v0.2.0-rc.1` for PowerShell zip + updated in-tree Node/Bash engines |
| PowerShell Gallery Publish | `v0.2.x` | Gated | Publish `HelixTui` via `Publish-PSResource` after maintainer acceptance |
| GitHub Packages (npm) | `v0.2.x` | Planned | Publish `@helix-origin-dev/helix-tui` for direct npm consumption |
| Future Ecosystem Bindings | `v0.3.0+` | Reserved | RubyGems, Maven/Gradle, NuGet, and OCI (`ghcr.io`) packages |

- **Near-Term Release & Distribution:**
  - Ship `v0.2.0-rc.1` through `pre-release.yml` and promote to stable `v0.2.0` once Windows zip assets and `SHA256SUMS.txt` verify cleanly.
  - Complete maintainer acceptance validation on `Robocopy-Tui.ps1` before publishing to the PowerShell Gallery (`NUGET_API_KEY` secret already configured; `-WhatIf` validated).
  - Publish `@helix-origin-dev/helix-tui` to GitHub Packages so downstream Node.js projects install by version instead of vendoring.
- **Longer-Term Roadmap:**
  - Add bindings for remaining GitHub Packages ecosystems (Ruby, Java, .NET, Docker/OCI) as registry support matures.
  - Explore an optional desktop GUI companion covering legacy PowerShell tool workflows (unplanned).

## 🧪 Verification Standards

- **PowerShell Suite (`tests/Run-Tests.ps1`):**
  - Runs non-interactive smoke tests on both Windows PowerShell 5.1 and `pwsh` 7+.
- **Node.js Suite (`node --test node/tests/*.test.mjs`):**
  - Pure `node:test` coverage across theme glyphs, key decoding, state transitions, and exact `W×H` frame rendering on Windows, Linux, and macOS.
- **Bash Suite (`bash tests/smoke-bash.sh`):**
  - Verifies Unicode and ASCII frame drawing at 60 columns on Linux and macOS.
