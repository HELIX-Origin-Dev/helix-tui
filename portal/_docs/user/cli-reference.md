---
title: "Command Reference"
description: "HELIX TUI module functions: configuration keys, runner parameters, controls, and exit behavior."
slug: "user/cli-reference"
category: "User"
weight: 3
---

HELIX TUI is a PowerShell module, so its "commands" are functions: import once with `Import-Module .\powershell\HelixTui\HelixTui.psd1`, then call them from your script. Everything below is exported by the module manifest; run `Get-Command -Module HelixTui` for the live list.

## Parameters

### Configuration (`Set-HelixTuiConfig`, `Get-HelixTuiConfig`, `Reset-HelixTuiConfig`, `Import-HelixTuiConfig`)

All keys are optional on `Set-` — omitted keys keep their current values — and validated on set (out-of-range or unknown enum values throw).

| Parameter | Default | Meaning |
| --- | --- | --- |
| `-GlyphMode Auto\|Utf8\|Oem\|Ascii` | `Auto` | Border glyph set; `Auto` detects from the console output encoding |
| `-ListRatio` | `0.38` | Actions-pane share of the content width (0.1–0.9) |
| `-MarginX` | `1` | Outer horizontal margin columns (0–10) |
| `-MinWidth` / `-MinHeight` | `60` / `18` | Smallest terminal the frame will draw into (minimums 20 / 10) |
| `-DetailTitle` | `DETAILS & STATUS` | Right pane title |
| `-ConsoleTitle` | `CONSOLE` | Bottom console pane title |
| `-LeftBorderColor` / `-DetailBorderColor` | `Cyan` / `Gray` | Pane border console colors (any `[ConsoleColor]` name) |
| `-ConsoleHistoryMax` | `60` | Retained console lines (≥ 1) |
| `-ConsolePlaceholder` | `(no output yet — run an action)` | Shown in an empty console pane |
| `-AppTitle` / `-LeftTitle` | `HELIX TUI` / `ACTIONS` | Runner title-bar and list-pane titles |
| `-BottomLeft` / `-BottomRight` | key hints / empty | Runner bottom-bar texts |
| `-Items` | none | Entries loaded for `Invoke-HelixTui` with no arguments |

`Import-HelixTuiConfig -Path` accepts the same keys from JSON (unknown keys warn and are ignored). JSON `Items` support `Id`/`Label`/`Detail` only — scriptblocks never come from files.

### Runner and items

| Function | Parameters / behavior |
| --- | --- |
| `Invoke-HelixTui [-Items] [-Title] [-LeftTitle] [-BottomLeft] [-BottomRight]` | Item-driven loop from `-Items` or config entries; omitted text parameters fall back to config. Returns the last selected item on Q/Esc |
| `ConvertTo-HelixTuiItem -Item` | Normalizes a string/hashtable/object to `Id`, `Label`, `DetailLines`, `Action`; throws without a label |

### Frame and drawing

| Function | Purpose |
| --- | --- |
| `Draw-ThreePane -Key -Title [-RightText -LeftTitle -LeftLines -DetailLines -BottomLeft -BottomRight]` | Single-draw entry for hand-driven loops; stable `-Key` per view enables diff updates |
| `Add-TuiConsoleLine -Line` | Append to the retained console tail |
| `Reset-TuiFrame` | Force the next draw to be a full frame |
| `Set-TuiCursorVisible -Visible` | Show/hide the console cursor (draws hide it; the runner restores it) |
| `Get-TuiGeometry -TermWidth -TermHeight` | Pane geometry for a given terminal size (config-aware) |

### Controls

| Function | Purpose |
| --- | --- |
| `Read-TuiKey` | Blocking raw key read (`[Console]::ReadKey($true)`) |
| `Read-TuiConfirmation -Prompt [-Detail]` | Y/N/Esc dialog on the shared frame; returns `$true`/`$false` |
| `Read-TuiTextInput -Label [-DefaultValue]` | Buffered in-pane text entry; Enter confirms, Esc uses the default |
| `Invoke-TuiMultiSelectList -Title -Items` | Multi-select list dialog rendered in the actions pane |
| `Show-FolderPickerDialog` | Folder choice dialog on the shared frame |
| `Get-TuiRightText [-IsAdministrator -ReadyText]` | Title-bar right text (`PS x.y | READY/READ-ONLY`) |

## Examples

```powershell
Import-Module .\powershell\HelixTui\HelixTui.psd1 -Force

# Configure once, in code or from JSON:
Set-HelixTuiConfig -ListRatio 0.35 -DetailTitle 'JOB DETAILS' -GlyphMode Ascii
Import-HelixTuiConfig -Path .\helix-tui.json
Get-HelixTuiConfig          # inspect the effective settings
Reset-HelixTuiConfig        # back to defaults

# Runner with entries from code, config, or JSON:
$selected = Invoke-HelixTui -Items @('Alpha', @{ Label = 'Beta'; Detail = 'Beta detail.' })
```

## Exit codes

Module functions throw on invalid configuration (out-of-range values; unknown JSON keys warn instead of throwing) and `Invoke-HelixTui` throws when no items are configured; otherwise functions return normally. The bundled scripts follow the usual convention: `tests/Run-Tests.ps1` exits 0 when the smoke suite passes and 1 otherwise, the robocopy example's `-SelfTest` exits 0 when its preview job succeeds (robocopy exit codes < 8 are success-class), and the interactive examples exit 1 with a warning when no interactive console is attached.
