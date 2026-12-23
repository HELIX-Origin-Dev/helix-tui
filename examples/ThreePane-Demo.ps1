<#
.SYNOPSIS
    HELIX TUI demo: a minimal three-pane app built on the HelixTui
    PowerShell module. Shows the embed contract — Import-Module once,
    then drive Draw-ThreePane / Add-TuiConsoleLine / Read-TuiKey from
    your own loop.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\examples\ThreePane-Demo.ps1
    pwsh -File .\examples\ThreePane-Demo.ps1
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$moduleRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'powershell\HelixTui'
Import-Module (Join-Path $moduleRoot 'HelixTui.psd1') -Force -DisableNameChecking

if (-not [Environment]::UserInteractive -or [Console]::IsOutputRedirected) {
    Write-Warning 'Interactive console required. Run in a real terminal window.'
    exit 1
}

$items = @('Alpha action', 'Bravo action', 'Charlie action', 'Delta action', 'Echo action')
$selected = 0
Add-TuiConsoleLine 'HELIX TUI demo started. Up/Down select, Enter confirm, Q quits.'

while ($true) {
    $leftLines = @(for ($i = 0; $i -lt $items.Count; $i++) {
        if ($i -eq $selected) { "> $($items[$i])" } else { "  $($items[$i])" }
    })
    $detailLines = @(
        "Selected: $($items[$selected])"
        ''
        'This pane is yours to fill: pass any plain-text lines via'
        '-DetailLines and Draw-ThreePane wraps and renders them.'
        ''
        'Console pane (bottom) shows the retained output tail fed'
        'by Add-TuiConsoleLine.'
    )
    $null = Draw-ThreePane -Key "demo-$selected" -Title 'HELIX TUI Demo' `
        -RightText (Get-TuiRightText) -LeftTitle 'ACTIONS' -LeftLines $leftLines `
        -DetailLines $detailLines `
        -BottomLeft '[Up/Down] Select  [Enter] Confirm  [Q] Quit' -BottomRight 'Demo'

    $key = Read-TuiKey
    if ($key.Key -eq [ConsoleKey]::UpArrow) {
        if ($selected -gt 0) { $selected-- }
    } elseif ($key.Key -eq [ConsoleKey]::DownArrow) {
        if ($selected -lt ($items.Count - 1)) { $selected++ }
    } elseif ($key.Key -eq [ConsoleKey]::Enter) {
        $confirmed = Read-TuiConfirmation -Prompt "Run '$($items[$selected])'?" -Detail 'Demo confirmation via Read-TuiConfirmation.'
        Add-TuiConsoleLine "$(Get-Date -Format HH:mm:ss) $($items[$selected]) confirmed=$confirmed"
        Reset-TuiFrame
    } elseif ($key.Key -eq [ConsoleKey]::Q -or $key.Key -eq [ConsoleKey]::Escape) {
        break
    }
}
