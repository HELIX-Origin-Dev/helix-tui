<#
.SYNOPSIS
    HELIX TUI demo: supply ENTRIES, the TUI owns the loop.

    Import the module, (optionally) configure it, hand it items —
    Invoke-HelixTui renders the three panes, handles navigation
    keys, shows each item's Detail in the right pane, and invokes
    the item's Action scriptblock on Enter. Your code only defines
    what the items are and what they do.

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

# Configure the TUI for this app (every key optional).
Set-HelixTuiConfig -ListRatio 0.35 -DetailTitle 'INFO' -ConsoleTitle 'LOG' -AppTitle 'HELIX TUI Demo'

if (-not [Environment]::UserInteractive -or [Console]::IsOutputRedirected) {
    Write-Warning 'Interactive console required. Run in a real terminal window.'
    exit 1
}

$items = @(
    @{
        Id     = 'alpha'
        Label  = 'Alpha action'
        Detail = @('Alpha detail, rendered by the TUI right pane.', 'Second detail line.')
        Action = {
            param($item)
            if (Read-TuiConfirmation -Prompt "Run '$($item.Label)'?" -Detail 'Demo confirmation via Read-TuiConfirmation.') {
                "$(Get-Date -Format HH:mm:ss) $($item.Label) ran."
            } else {
                "$(Get-Date -Format HH:mm:ss) $($item.Label) cancelled."
            }
        }
    }
    @{
        Id     = 'bravo'
        Label  = 'Bravo action (no dialog)'
        Detail = 'Single-string Detail becomes one detail line.'
        Action = { param($item) "$(Get-Date -Format HH:mm:ss) $($item.Label) ran immediately." }
    }
    'Charlie action (no detail, no action)'
)

# Load the entries into the TUI and let it drive: Up/Down/Home/End
# navigate, Enter runs the item Action, Q/Esc exits and returns the
# last selected item.
$lastSelected = Invoke-HelixTui
Clear-Host
if ($lastSelected) {
    Write-Host "Demo exited. Last selected item: $($lastSelected.Label) [$($lastSelected.Id)]"
} else {
    Write-Host 'Demo exited with no selection.'
}
