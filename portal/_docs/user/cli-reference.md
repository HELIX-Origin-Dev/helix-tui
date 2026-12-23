---
title: "Command Reference"
description: "HELIX TUI module functions: configuration keys, runner parameters, controls, and exit behavior."
slug: "user/cli-reference"
category: "User"
weight: 3
---

HELIX TUI is a PowerShell module, so its "commands" are functions: import once with `Import-Module .\powershell\HelixTui\HelixTui.psd1`, then call them from your script.

## Parameters

### Configuration (`Set-HelixTuiConfig`, `Get-HelixTuiConfig`, `Reset-HelixTuiConfig`, `Import-HelixTuiConfig`)

| Parameter | Default | Meaning |
| --- | --- | --- |
| `-GlyphMode Auto\|Utf8\|Oem\|Ascii` | `Auto` | Border glyph set; `Auto` detects from the console output encoding |
| `-ListRatio` | `0.38` | Actions-pane share of the content width (0.1–0.9) |
| `-MarginX` | `1` | Outer horizontal margin columns (0–10) |
| `-MinWidth` / `-MinHeight` | `60` / `18` | Smallest terminal the frame will draw into |
| `-DetailTitle` | `DETAILS & STATUS` | Right pane title |
| `-ConsoleTitle` | `CONSOLE` | Bottom console pane title |
| `-LeftBorderColor` / `-DetailBorderColor` | `Cyan` / `Gray` | Pane border console colors |
| `-ConsoleHistoryMax` | `60` | Retained console lines |
| `-ConsolePlaceholder` | `(no output yet — run an action)` | Shown in an empty console pane |
| `-AppTitle` / `-LeftTitle` | `HELIX TUI` / `ACTIONS` | Runner title-bar and list-pane titles |
| `-BottomLeft` / `-BottomRight` | key hints / empty | Runner bottom-bar texts |
| `-Items` | none | Entries loaded for `Invoke-HelixTui` with no arguments |

### Runner and frame

| Function | Purpose |
| --- | --- |
| `Invoke-HelixTui [-Items] [-Title] [-LeftTitle] [-BottomLeft] [-BottomRight]` | Item-driven loop: renders entries, handles keys, runs actions, returns the last selected item |
| `ConvertTo-HelixTuiItem` | Normalizes a string/hashtable/object entry to `Id`/`Label`/`DetailLines`/`Action` |
| `Draw-ThreePane -Key -Title [-LeftLines -DetailLines ...]` | Single-draw entry if you drive your own loop instead of the runner |
| `Add-TuiConsoleLine` / `Reset-TuiFrame` / `Set-TuiCursorVisible` | Console tail append, full-redraw reset, cursor visibility |

### Controls

`Read-TuiKey`, `Read-TuiConfirmation`, `Read-TuiTextInput`, `Invoke-TuiMultiSelectList`, `Show-FolderPickerDialog`, `Get-TuiRightText` — dialogs and inputs rendered on the same frame.

## Examples

```powershell
Import-Module .\powershell\HelixTui\HelixTui.psd1 -Force
Set-HelixTuiConfig -ListRatio 0.35 -DetailTitle 'JOB DETAILS' -GlyphMode Ascii
Import-HelixTuiConfig -Path .\helix-tui.json   # same keys from JSON
$selected = Invoke-HelixTui -Items @('Alpha', @{ Label = 'Beta'; Detail = 'Beta detail.' })
```

## Exit codes

Module functions throw on invalid configuration (out-of-range values, unknown JSON-only keys warn instead) and `Invoke-HelixTui` throws when no items are configured; otherwise functions return normally. The bundled scripts follow the usual convention: `tests/Run-Tests.ps1` and `examples/Robocopy-Tui.ps1 -SelfTest` exit 0 on success and 1 on failure, and the interactive examples exit 1 with a warning when no interactive console is attached.
