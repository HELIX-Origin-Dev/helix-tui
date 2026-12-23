---
title: "TUI Layout & Usage"
description: "The HELIX TUI three-pane layout, keybindings, and the item-driven usage contract."
slug: "user/tui"
category: "User"
weight: 2
---

## Layout

![HELIX TUI three-pane preview](/assets/img/tui-preview.png)

Every HELIX TUI screen is the same three-pane frame: an **actions/list pane** on the left (your items, `>` marks the selection), a **details & status pane** on the right (the selected item's `Detail` lines, wrapped), a wide **console pane** across the bottom showing the retained output tail fed by `Add-TuiConsoleLine`, a framed title bar, and a framed bottom hint bar. The frame is drawn once per view and terminal size; navigation rewrites only the interior rows that changed, with the cursor hidden while drawing, so moving the selection never repaints the whole screen and no caret ever blinks mid-frame.

```mermaid
flowchart LR
    Items["Your items<br/>Label / Detail / Action"] --> Runner["Invoke-HelixTui<br/>navigation + keys"]
    Runner --> Draw["Draw-ThreePane<br/>diff-only row updates"]
    Runner --> Action["Item Action scriptblock<br/>(on Enter)"]
    Action --> Console["Console pane<br/>returned lines"]
    Console --> Draw
```

## Keybindings

| Key | Action |
| --- | --- |
| Up / Down | Move selection in the actions pane |
| Home / End | Jump to first / last item |
| Enter | Run the selected item's `Action` (if any) |
| Q or Esc | Exit `Invoke-HelixTui`; returns the last selected item |
| Y / N / Esc | Answer `Read-TuiConfirmation` dialogs |
| Enter / Esc | Confirm / use default in `Read-TuiTextInput` |
| Space / arrows / Enter | Toggle, move, confirm in `Invoke-TuiMultiSelectList` |

## Supplying entries

Entries are data, never hard-coded into the TUI. An item is a hashtable or object with a required `Label`, plus optional `Id`, `Detail` (string or string array, shown in the right pane), and `Action` (a scriptblock invoked on Enter with the item as its argument). A bare string item is shorthand for a label-only item. Supply entries three ways — directly, via config, or from JSON:

```powershell
$items = @(
    @{ Id = 'copy'; Label = 'Copy files'; Detail = @('Copies src to dst.', 'Asks first.');
       Action = { param($item) if (Read-TuiConfirmation -Prompt 'Copy now?') { 'Copy done.' } else { 'Cancelled.' } } }
    'Plain item (no detail, no action)'
)
$selected = Invoke-HelixTui -Items $items
"Last selected: $($selected.Label)"
```

```powershell
# Or load entries once into config (JSON carries Id/Label/Detail only):
Set-HelixTuiConfig -Items $items
Invoke-HelixTui                       # no -Items: uses the configured entries
Import-HelixTuiConfig -Path .\items.json
```

## Actions and the console pane

Actions run in your session and can use the full control surface before doing their work:

```powershell
Action = {
    param($item)
    $name = Read-TuiTextInput -Label 'Enter a name' -DefaultValue 'demo'
    $flags = Invoke-TuiMultiSelectList -Title 'Options' -Items @('Verbose', 'Parallel')
    Add-TuiConsoleLine "Starting $name with $($flags -join ', ')"
    # ... do the real work ...
    'Finished.'   # returned strings land in the console pane
}
```

The console pane keeps a configurable tail (default 60 lines, `-ConsoleHistoryMax`); `Add-TuiConsoleLine` appends at any time, including from long-running actions for progress logging. After an action that drew its own dialogs, the runner resets the frame so the next draw is clean.

## Configuration

Titles, border colors, glyph mode (Auto/Utf8/Oem/Ascii), list-pane ratio, margins, minimum terminal size, and placeholder/history behavior are all configuration, not code — set them in code or JSON and every subsequent draw (including dialogs) honors them. See [Command Reference](/user/cli-reference/).

## Troubleshooting

- **"Terminal too small"** — resize to at least the configured minimum (default 60×18, `-MinWidth`/`-MinHeight`) and press any key; the frame redraws at the new size.
- **"Interactive console required"** — `Invoke-HelixTui` refuses to run with redirected output; run in a real terminal window, or use a script's headless mode (e.g. the robocopy example's `-SelfTest`) for automation.
- **Box-drawing glyphs look wrong** — leave `-GlyphMode` on `Auto` (it picks UTF-8 rounded lines, OEM block elements, or ASCII from the console encoding), or force `-GlyphMode Ascii` for legacy hosts; the UTF-8 output encoding is set by the host script, the module never changes your console permanently.
- **Selection does not move** — you are probably inside a dialog (`Read-TuiConfirmation`/`Read-TuiTextInput` own the keyboard until answered); Esc cancels back to the list.
