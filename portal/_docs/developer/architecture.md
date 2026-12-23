---
title: "Architecture"
description: "How the HELIX TUI module is put together: engine modules, config flow, and the draw/update path."
slug: "developer/architecture"
category: "Developer"
weight: 1
---

HELIX TUI is a PowerShell module (`powershell/HelixTui`) with a root loader (`HelixTui.psm1` + `HelixTui.psd1` manifest) over four engine modules under `Engine/`. The engine is preserved from the HELIX PowerShell tools — `Frame.psm1` was byte-identical across windows-utility-manager, windows-cfa-manager, and windows-mklink-tui — and generalized so consuming scripts own only their entries and actions.

## Modules/components

| Module | Role |
| --- | --- |
| `Engine/Config.psm1` | Configuration singleton (`$global:HelixTuiConfig`): defaults, validated `Set-`, snapshot `Get-`, `Reset-`, JSON `Import-` |
| `Engine/Theme.psm1` | Glyph sets by encoding/capability (UTF-8 rounded, OEM block, ASCII), dimensions, legacy panel/header/footer writers |
| `Engine/Frame.psm1` | Three-pane geometry, full-frame draw, content-diff row updates, colorized row rendering, console history, cursor control |
| `Engine/Controls.psm1` | Key reading, confirmation/text-input dialogs, folder picker, multi-select list — all rendered through the shared frame |
| `Engine/App.psm1` | Item normalization (`ConvertTo-HelixTuiItem`) and the item-driven runner loop (`Invoke-HelixTui`) |

## Flows

```mermaid
flowchart TD
    Import["Import-Module HelixTui.psd1"] --> Load["Root loader imports<br/>Config → Theme → Frame → Controls → App"]
    Load --> Cfg["Engine reads live config<br/>on every call"]
    Items["Consumer items<br/>(-Items / config / JSON)"] --> Runner["Invoke-HelixTui loop"]
    Cfg --> Runner
    Runner --> Draw{"Draw-ThreePane"}
    Draw -->|first / view or size change| Full["Full frame draw"]
    Draw -->|navigation only| Diff["Changed interior rows only"]
    Runner -->|Enter| Action["Item Action scriptblock"]
    Action --> Console["Add-TuiConsoleLine tail"]
    Console --> Draw
```

Two invariants keep navigation smooth: the draw **key is stable per view** (a changed key forces a full `Clear-Host` redraw, so the runner never changes it while navigating), and **all interior text goes through one formatter** (`Format-BoxLine`/`Write-ColorizedRow`) shared by the full-draw and diff paths, so the two can never disagree on padding, insets, or truncation. The cursor is hidden during draws and parked on the always-blank last row; `Invoke-HelixTui` restores it in a `finally` block.
