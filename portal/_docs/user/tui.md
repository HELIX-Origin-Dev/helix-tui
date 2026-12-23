---
title: "TUI Layout & Usage"
description: "The HELIX TUI three-pane layout, keybindings, and the item-driven usage contract."
slug: "user/tui"
category: "User"
weight: 2
---

## Layout

![HELIX TUI three-pane preview](/assets/img/tui-preview.png)

Every HELIX TUI screen is the same three-pane frame: an **actions/list pane** on the left (your items, `>` marks the selection), a **details & status pane** on the right (the selected item's `Detail` lines, wrapped), a wide **console pane** across the bottom showing the retained output tail fed by `Add-TuiConsoleLine`, a framed title bar, and a framed bottom hint bar. The frame is drawn once per view and terminal size; navigation rewrites only the interior rows that changed, with the cursor hidden while drawing, so moving the selection never repaints the whole screen.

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

## Supplying entries

Entries are data, never hard-coded into the TUI: pass them to `Invoke-HelixTui -Items`, load them into config with `Set-HelixTuiConfig -Items $items`, or put `Id`/`Label`/`Detail` entries in a JSON file for `Import-HelixTuiConfig`. Each item needs a `Label`; `Detail` (string or string array) fills the right pane; the optional `Action` scriptblock receives the item and any strings it returns are appended to the console pane.

```powershell
$items = @(
    @{ Id = 'copy'; Label = 'Copy files'; Detail = 'Copies src to dst.';
       Action = { param($item) if (Read-TuiConfirmation -Prompt 'Copy now?') { 'Copy done.' } else { 'Cancelled.' } } }
    'Plain item (no action)'
)
$selected = Invoke-HelixTui -Items $items
```

## Actions and the console pane

Actions run in your session and can use the full control surface — `Read-TuiConfirmation`, `Read-TuiTextInput`, `Invoke-TuiMultiSelectList`, `Show-FolderPickerDialog` — before doing their work. Log progress with `Add-TuiConsoleLine` (the pane keeps a configurable tail, default 60 lines); after an action that drew its own dialogs, `Invoke-HelixTui` resets the frame so the next draw is clean.

## Configuration

Titles, border colors, glyph mode (Auto/Utf8/Oem/Ascii), list-pane ratio, margins, minimum terminal size, and placeholder/history behavior are all configuration, not code — see [Command Reference](/user/cli-reference/).
