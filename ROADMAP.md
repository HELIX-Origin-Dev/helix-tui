# Roadmap — HELIX TUI

## Current state

- **0.1.0 (initial release):** PowerShell 5.1/7+ module with the preserved three-pane engine, full configuration (`Engine/Config.psm1`), item-driven runner (`Invoke-HelixTui`), examples, and smoke tests green on both hosts. HELIX TUI stays at 0.1.0 until this release actually ships; the release is gated on the maintainer's acceptance test in a real consumer script (the robocopy example).

## Next

- **Hybrid multi-language engine (in-tree):** added the zero-dependency Node.js ESM package (`node/` → `@helix-origin-dev/helix-tui`) and sourceable POSIX Bash library (`bash/helix-tui.sh`), with cross-platform CI jobs (`test-node` on 3 OSes, `test-bash` on Linux/macOS) alongside PowerShell 5.1/7+.
- **Research-backed engine audit fixes (in-tree, 2026-12-24)**: VT-processing enablement for alt-buffer in classic conhost (graceful degrade + mode restore), Ctrl+C captured as input with clean quit semantics, VT escape-sequence coalescing for arrow keys under PS 5.1 + Windows Terminal VT input, clamped cursor positioning (out-of-range sets throw in WT), UTF-8 BOM requirement for PS 5.1 glyph safety, vendored copies re-synced byte-identical (canonical == lab == standards). Smoke green on Windows PowerShell 5.1 and pwsh 7.
- **Packaging as a proper installable module**: publish to the PowerShell Gallery (`Publish-PSResource`, manifest complete) so `Install-PSResource HelixTui` + import-by-name replaces raw vendored copies; release zip remains the manual fallback. Gallery API key is ready (org secret `NUGET_API_KEY`, all-packages scope with updates, expires ~2027-12 — rotate then; `-WhatIf` publish validated) — **publish held pending the maintainer's own acceptance validation** of 0.1.0 before anything is uploaded.
- Maintainer acceptance pass on the robocopy example, then tag and publish the 0.1.0 release (GitHub Release notes rendered from `CHANGELOG.md`; module zip attached by the release workflow).

## Future (reserved for later releases)

- Node package via GitHub Packages (npm), deliberately more advanced than the PowerShell version.
- Ruby (RubyGems), Java (Maven/Gradle), .NET (NuGet), and Docker/OCI (ghcr.io) packages for every other ecosystem GitHub Packages supports.
- A GUI tool covering the dropped PowerShell tools' functionality may still happen someday (unplanned).
