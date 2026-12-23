---
title: "Architecture"
description: "How the HELIX TUI module is put together: engine modules, config flow, and the draw/update path."
slug: "developer/architecture"
category: "Developer"
weight: 1
---

HELIX TUI is a PowerShell module (`powershell/HelixTui`) with a root loader (`HelixTui.psm1` + `HelixTui.psd1` manifest) over four engine modules under `Engine/`. The engine is preserved from the HELIX PowerShell tools — `Frame.psm1` was byte-identical across windows-utility-manager, windows-cfa-manager, and windows-mklink-tui — and generalized in two ways: all chrome (glyphs, titles, colors, geometry, limits) moved into a runtime configuration singleton, and content moved out of the frame code into consumer-supplied items.

## Modules/components

| Module | Role |
| --- | --- |
| `Engine/Config.psm1` | Configuration singleton (`$global:HelixTuiConfig`): defaults, validated `Set-`, snapshot `Get-`, `Reset-`, JSON `Import-` (data keys only, never code). Imported first so every engine module can read it. |
| `Engine/Theme.psm1` | Glyph sets by encoding/capability (UTF-8 rounded, OEM block, ASCII — `Get-TuiGlyphs` honors `-GlyphMode`), dimensions, legacy panel/header/footer writers. |
| `Engine/Frame.psm1` | Three-pane geometry (`Get-TuiGeometry`, config-aware ratio/margin), full-frame draw, content-diff row updates, colorized row rendering, console history with configurable cap, cursor hide/park/restore helpers. |
| `Engine/Controls.psm1` | Key reading, confirmation/text-input dialogs, folder picker, multi-select list — all rendered through the shared frame, never as loose line prompts. |
| `Engine/App.psm1` | Item normalization (`ConvertTo-HelixTuiItem`) and the item-driven runner loop (`Invoke-HelixTui`): selection state, detail routing, action invocation, cursor restore in `finally`. |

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

```mermaid
sequenceDiagram
    participant App as Invoke-HelixTui
    participant Frame as Draw-ThreePane
    participant Act as Item Action
    App->>Frame: Draw (stable key, selection lines)
    Frame-->>App: geometry
    App->>App: Read-TuiKey (cursor hidden, parked)
    alt Enter on item with Action
        App->>Act: & Action item
        Act-->>App: result lines
        App->>Frame: console tail appends (diff rows)
    else Q / Esc
        App->>App: restore cursor (finally)
        App-->>App: return selected item
    end
```

Two invariants keep navigation smooth: the draw **key is stable per view** (a changed key forces a full `Clear-Host` redraw, so the runner never changes it while navigating — selection changes are content diffs), and **all interior text goes through one formatter** (`Format-BoxLine`/`Write-ColorizedRow`) shared by the full-draw and diff paths, so the two can never disagree on padding, insets, or truncation. The cursor is hidden during draws and parked on the always-blank last row (writing the final screen cell would scroll the viewport); `Invoke-HelixTui` restores it in a `finally` block so dialogs and errors never strand a hidden cursor.

Configuration flows one way: consumers mutate the singleton (`Set-`/`Import-`), engine functions snapshot it per call (`Get-HelixTuiConfig`), and nothing in the engine writes config back. JSON import validates through the same `Set-` path, so file-loaded settings get identical range/enum enforcement as code-loaded ones.
