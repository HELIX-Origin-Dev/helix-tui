# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html). The version source is the repository-root `VERSION` file.

## [Unreleased]

## [0.2.0] - 2026-12-25

Multi-language TUI release adding the zero-dependency Node.js ESM package (`@helix-origin-dev/helix-tui`) and POSIX Bash library alongside the PowerShell 5.1/7+ module.

### Added

- **Node.js ESM package (`node/` → `@helix-origin-dev/helix-tui`):** zero-dependency three-pane TUI engine with `rounded`/`square`/`ascii` glyphs, visible-width row helpers, CSI+SS3 key decoding with split-escape holding, pure ring-buffer/cursor/prompt state helpers, exact `W×H` `renderThreePane()`, `runThreePaneApp()` terminal lifecycle runner, runnable demo (`node/examples/three-pane-demo.mjs`), and `node:test` unit suite.
- **POSIX Bash library (`bash/helix-tui.sh`):** sourceable Bash 4+ helpers for Unicode/ASCII box drawing, exact-width title/hint/KV rows, alternate screen control, and `tui_read_key`, plus non-interactive smoke test (`tests/smoke-bash.sh`).
- **Multi-language CI:** added `test-node` (ubuntu/macos/windows, Node 22) and `test-bash` (ubuntu/macos) jobs to `.github/workflows/ci.yml`.

## [0.1.0] - 2026-12-22

### Added

- **Initial release — reusable three-pane TUI engine for PowerShell 5.1 and 7+:** the proven HELIX three-pane frame (actions list, details & status, retained console pane, bottom key bar) preserved from the HELIX PowerShell tools, packaged as an importable module (`powershell/HelixTui`) with glyph-aware rendering (UTF-8/OEM/ASCII), size-stable redraws, and content-diff navigation updates.
- **Full configuration:** `Get-HelixTuiConfig` / `Set-HelixTuiConfig` / `Reset-HelixTuiConfig` / `Import-HelixTuiConfig` — glyph mode, pane ratio/margins, minimum terminal size, pane titles, border colors, console history/placeholder, app title and bottom hints are all configurable in code or from a JSON file, validated on set.
- **Item-driven runner:** entries are data, not hard-coded — supply items (label, detail, optional action scriptblock) via `-Items`, config, or JSON and `Invoke-HelixTui` owns rendering, navigation, detail display, and action invocation.
- **Controls:** key reading, confirmation and text-input dialogs, folder picker, and multi-select list on the shared frame.
- **Examples:** `ThreePane-Demo.ps1` (minimal item-driven loop) and `Robocopy-Tui.ps1` (real consumer: preview/copy/mirror/clear robocopy jobs with confirmations), plus a non-interactive smoke test (`tests/Smoke.ps1`, also wired as `tests/Run-Tests.ps1`) passing on Windows PowerShell 5.1 and pwsh 7+.
