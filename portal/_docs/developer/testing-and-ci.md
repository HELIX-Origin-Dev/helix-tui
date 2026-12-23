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
| `tests/Smoke.ps1` | Module imports, exported surface, geometry math, configuration defaults/set/JSON-import/reset, item loading and normalization, glyph resolution, cursor-toggle safety, demo parse |
| `tests/Run-Tests.ps1` | Org-standard entry point: runs `Smoke.ps1` and propagates its exit code |
| `examples/ThreePane-Demo.ps1` | The item-driven runner end to end (interactive; parse-checked by the smoke test) |
| `examples/Robocopy-Tui.ps1 -SelfTest` | A real consumer's robocopy plumbing headlessly (demo data + `/L` preview) |

## Running locally

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1
pwsh -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\examples\Robocopy-Tui.ps1 -SelfTest
```

Both hosts must pass: Windows PowerShell 5.1 and PowerShell 7+ are separate supported targets, and script files carrying non-ASCII must be UTF-8 with BOM so 5.1 reads them correctly.

## CI

The release workflow's verify job runs `tests/Run-Tests.ps1` on `windows-latest` under both `powershell` (5.1) and `pwsh` (7+) before packaging; the hourly release-scan rebuilds only missing assets. Pull requests run the same suite through the org gate (PowerShell profile: suite on PS 5.1 **and** 7+), and the Pages workflow rebuilds this docs site on any `portal/**` change.
