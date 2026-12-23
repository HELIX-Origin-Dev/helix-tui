---
title: "Testing & CI"
description: "HELIX TUI test suite map, how to run it locally on both PowerShell hosts, and what CI enforces."
slug: "developer/testing-and-ci"
category: "Developer"
weight: 2
---

## Suite map

The test surface is one non-interactive smoke suite plus the examples as executable documentation:

| Path | What it proves |
| --- | --- |
| `tests/Smoke.ps1` | Module imports; exported surface (config, runner, frame, controls); geometry math (pane widths sum to content width); configuration defaults, `Set-` validation effects on geometry, JSON import (keys and `Items`), `Reset-` restore; item loading and normalization (hashtable+action, plain string, JSON entries); glyph resolution; cursor-toggle safety on redirected hosts; demo parse |
| `tests/Run-Tests.ps1` | Org-standard entry point: runs `Smoke.ps1` and propagates its exit code |
| `examples/ThreePane-Demo.ps1` | The item-driven runner end to end (interactive; parse-checked by the smoke test) |
| `examples/Robocopy-Tui.ps1 -SelfTest` | A real consumer's robocopy plumbing headlessly (demo data + `/L` preview, exit-verdict mapping) |

What the smoke suite deliberately does not cover is pixel-level drawing: frame diffing, cursor parking, and dialog rendering need a real console, so they are verified by the maintainer running the examples interactively (the robocopy example is the acceptance test) rather than by faking a terminal in CI.

## Running locally

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1
pwsh -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\examples\Robocopy-Tui.ps1 -SelfTest
```

Both hosts must pass: Windows PowerShell 5.1 and PowerShell 7+ are separate supported targets, and script files carrying non-ASCII must be UTF-8 with BOM so 5.1 reads them correctly (the lab audit enforces this org-wide).

## CI

`ci.yml` runs `tests/Run-Tests.ps1` on `windows-latest` under both `powershell` (5.1) and `pwsh` (7+) on every push and pull request. The release workflow's verify job runs the same suite before packaging, then stages the module payload (`powershell/` + `examples/` + LICENSE/VERSION) into the release zip with SHA256SUMS; the hourly release-scan rebuilds only missing assets. Pull requests also run through the org gate (PowerShell profile: suite on PS 5.1 **and** 7+, plus the org audit), and the Pages workflow rebuilds this docs site on any `portal/**` change.

Adding tests: extend `tests/Smoke.ps1` with `Assert-True` cases in the existing sections (exports, geometry, configuration, items) rather than adding a second harness — the suite must stay runnable non-interactively on both hosts, so anything needing a live keypress belongs in an example's `-SelfTest`-style mode instead.
