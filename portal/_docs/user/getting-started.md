---
title: "Getting Started"
description: "What HELIX TUI is, how to import it into a PowerShell script, and how to configure it for your own app."
slug: "user/getting-started"
category: "User"
weight: 1
---

The **HELIX TUI** is the reusable three-pane terminal UI engine from the HELIX PowerShell tools, packaged as a module any PowerShell script can import: supply your entries (label, detail, optional action) and the TUI owns rendering, navigation, and the console pane.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+ (`pwsh`) — one codebase, dual-host tested.
- A real interactive console at least 60×18 (Windows Terminal or conhost); the TUI checks size and asks you to resize rather than breaking the frame.
- No dependencies and no network activity: the module is source-only PowerShell under `powershell/HelixTui`.

## Install/Launch

Clone the repo (or download the release zip and extract it), then import the module once in your script and hand it your items:

```powershell
Import-Module .\powershell\HelixTui\HelixTui.psd1 -Force

$items = @(
    @{ Label = 'First action'; Detail = 'Shown in the right pane.'; Action = { param($i) 'Done.' } }
    'Second plain item'
)
Invoke-HelixTui -Items $items
```

## First run

Run the bundled examples to see the frame, the item runner, and a real consumer script:

```powershell
powershell -ExecutionPolicy Bypass -File .\examples\ThreePane-Demo.ps1
powershell -ExecutionPolicy Bypass -File .\examples\Robocopy-Tui.ps1 -SelfTest
```

Up/Down select, Enter runs the item's action, Q or Esc exits — see [TUI Layout & Usage](/user/tui/) for the full key map.

## Configuration/Data locations

HELIX TUI keeps all state in memory for the importing session: call `Set-HelixTuiConfig` in code or load settings with `Import-HelixTuiConfig -Path .\config.json`. Nothing is written to disk by the TUI itself; only your own item actions decide what persists. See [Command Reference](/user/cli-reference/) for every key.

## Next steps

- Learn the layout, keys, and item contract: [TUI Layout & Usage](/user/tui/).
- Configure titles, colors, glyphs, and pane ratios: [Command Reference](/user/cli-reference/).
- See how the engine fits together: [Architecture](/developer/architecture/).
