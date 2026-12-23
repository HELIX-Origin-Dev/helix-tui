---
title: "Getting Started"
description: "What HELIX TUI is, how to import it into a PowerShell script, and how to configure it for your own app."
slug: "user/getting-started"
category: "User"
weight: 1
---

The **HELIX TUI** is the reusable three-pane terminal UI engine from the HELIX PowerShell tools, packaged as a module any PowerShell script can import: supply your entries (label, detail, optional action) and the TUI owns rendering, navigation, and the console pane.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+ (`pwsh`) — one codebase, tested on both hosts by the smoke suite.
- A real interactive console at least 60×18 (Windows Terminal or conhost recommended); smaller terminals get a resize prompt instead of a broken frame.
- No dependencies, no network activity, no telemetry: the module is source-only PowerShell under `powershell/HelixTui`, and it writes nothing to disk by itself.

```powershell
$PSVersionTable.PSVersion
Import-Module .\powershell\HelixTui\HelixTui.psd1 -Force
Get-Command -Module HelixTui
```

## Install/Launch

Clone the repo (or download the `helix-tui-v0.1.0-win.zip` release asset and extract it), then import the module once at the top of your script and hand it your items — there is no separate launcher to run:

```powershell
Import-Module .\powershell\HelixTui\HelixTui.psd1 -Force

# Optional: configure once for your app (defaults apply to anything omitted).
Set-HelixTuiConfig -AppTitle 'My App' -ListRatio 0.35 -DetailTitle 'ABOUT'

$items = @(
    @{ Id = 'hello'; Label = 'Say hello'; Detail = 'Runs the hello action.';
       Action = { param($item) 'Hello from HELIX TUI.' } }
    @{ Id = 'about'; Label = 'About'; Detail = 'Plain item: no action, selection only.' }
)
Invoke-HelixTui -Items $items
```

Press Up/Down to move, Enter to run an action, Q to quit.

## First run

Run the bundled examples to see the frame and a real consumer script before writing your own:

```powershell
# Smallest possible item-driven loop (arrow keys, confirmation dialog, console pane):
powershell -ExecutionPolicy Bypass -File .\examples\ThreePane-Demo.ps1

# Robocopy job runner built entirely on HELIX TUI items.
# Interactive (needs a real terminal window):
powershell -ExecutionPolicy Bypass -File .\examples\Robocopy-Tui.ps1
# Headless plumbing check (creates demo data, prints a /L preview, exits 0):
powershell -ExecutionPolicy Bypass -File .\examples\Robocopy-Tui.ps1 -SelfTest
```

Both examples create their demo data on first run and ask before anything destructive (copy/mirror/clear in the robocopy script).

## Configuration/Data locations

HELIX TUI keeps all state in memory for the importing session — there are no config files, caches, or data directories created by the module itself:

- **In code:** `Set-HelixTuiConfig` (validated; bad ranges throw instead of corrupting the frame), `Get-HelixTuiConfig` to inspect the effective settings, `Reset-HelixTuiConfig` to restore defaults.
- **From JSON:** `Import-HelixTuiConfig -Path .\helix-tui.json` loads the same keys from disk (`GlyphMode`, `ListRatio`, titles, colors, `Items`, and so on). JSON can carry data only — never scriptblocks — so a config file can never execute code by itself.
- **Your actions' data:** only your own item `Action` scriptblocks decide what persists; use the console pane (`Add-TuiConsoleLine`) for progress and keep any files your script writes under your own control.

## Next steps

- Learn the layout, keys, and item contract: [TUI Layout & Usage](/user/tui/).
- Configure titles, colors, glyphs, and pane ratios: [Command Reference](/user/cli-reference/).
- See how the engine fits together: [Architecture](/developer/architecture/).
