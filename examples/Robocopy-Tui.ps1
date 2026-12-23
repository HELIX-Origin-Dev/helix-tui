<#
.SYNOPSIS
    Robocopy TUI — a local test consumer for HELIX TUI.

.DESCRIPTION
    A small robocopy job runner built entirely on the HelixTui
    PowerShell module: entries are supplied as HELIX TUI items and
    Invoke-HelixTui owns rendering, navigation, detail pane, and
    action invocation. Each job's Action calls robocopy.exe and
    returns its output lines into the TUI console pane.

    Run normally for the interactive TUI (real terminal window).
    Run with -SelfTest to verify the robocopy plumbing headlessly
    (creates demo data, runs a /L preview, prints the result).

.PARAMETER Source
    Source folder. Default: .\robocopy-demo-data\src next to this script.

.PARAMETER Destination
    Destination folder. Default: .\robocopy-demo-data\dst next to this script.

.PARAMETER SelfTest
    Non-interactive: set up demo data, run the preview job, print
    its output, and exit.

.PARAMETER HelixTuiRoot
    Local HELIX TUI repo root containing powershell\HelixTui.
    Default: D:\Projects\HELIX-Origin-Dev\repos\helix-tui

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\examples\Robocopy-Tui.ps1
    pwsh -File .\examples\Robocopy-Tui.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\examples\Robocopy-Tui.ps1 -SelfTest
#>
[CmdletBinding()]
param(
    [string]$Source = '',
    [string]$Destination = '',
    [switch]$SelfTest,
    [string]$HelixTuiRoot = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

if ([string]::IsNullOrWhiteSpace($Source)) {
    $Source = Join-Path $PSScriptRoot 'robocopy-demo-data\src'
}
if ([string]::IsNullOrWhiteSpace($Destination)) {
    $Destination = Join-Path $PSScriptRoot 'robocopy-demo-data\dst'
}
$script:RoboSource = $Source
$script:RoboDestination = $Destination

function Initialize-RobocopyDemoData {
    $dataRoot = Split-Path -Parent $script:RoboSource
    $sub = Join-Path $script:RoboSource 'subfolder'
    New-Item -ItemType Directory -Force -Path $sub | Out-Null
    $files = @{
        'hello.txt'              = 'Hello from the HELIX TUI robocopy test source.'
        'notes.txt'              = 'Second sample file for copy and mirror previews.'
        'subfolder\nested.txt'   = 'Nested file proving /E recursive copies.'
    }
    foreach ($name in $files.Keys) {
        $path = Join-Path $script:RoboSource $name
        if (-not (Test-Path -LiteralPath $path)) {
            Set-Content -LiteralPath $path -Value $files[$name] -Encoding UTF8
        }
    }
    if (-not (Test-Path -LiteralPath $script:RoboDestination)) {
        New-Item -ItemType Directory -Force -Path $script:RoboDestination | Out-Null
    }
    Write-Host "Demo data ready:`n  src: $script:RoboSource`n  dst: $script:RoboDestination"
}

function Invoke-RobocopyJob {
    param([Parameter(Mandatory = $true)][string[]]$RoboArgs)
    $output = & robocopy.exe @RoboArgs 2>&1
    $code = $LASTEXITCODE
    $lines = @($output | ForEach-Object { [string]$_ })
    $verdict = if ($code -lt 8) { 'OK' } else { 'FAILED' }
    return @($lines + "robocopy exit=$code ($verdict) args: $($RoboArgs -join ' ')")
}

function Invoke-RobocopyPreview {
    return Invoke-RobocopyJob -RoboArgs @($script:RoboSource, $script:RoboDestination, '/E', '/L', '/NP', '/NJH')
}

function Invoke-RobocopyCopy {
    return Invoke-RobocopyJob -RoboArgs @($script:RoboSource, $script:RoboDestination, '/E', '/NP', '/NJH')
}

function Invoke-RobocopyMirror {
    return Invoke-RobocopyJob -RoboArgs @($script:RoboSource, $script:RoboDestination, '/MIR', '/NP', '/NJH')
}

function Clear-RobocopyDestination {
    $dest = $script:RoboDestination
    if (Test-Path -LiteralPath $dest) {
        Get-ChildItem -LiteralPath $dest -Force | Remove-Item -Recurse -Force
        return "Destination cleared: $dest"
    }
    return "Destination already absent: $dest"
}

Initialize-RobocopyDemoData

if ($SelfTest) {
    Write-Host '--- robocopy preview (/L) ---'
    Invoke-RobocopyPreview | ForEach-Object { Write-Host $_ }
    exit 0
}

# Interactive test requires a real console (HELIX TUI checks this too).
if (-not [Environment]::UserInteractive -or [Console]::IsOutputRedirected) {
    Write-Warning 'Interactive console required. Run in a real terminal window, or use -SelfTest.'
    exit 1
}

if ([string]::IsNullOrWhiteSpace($HelixTuiRoot)) {
    $repoCandidate = Split-Path -Parent $PSScriptRoot
    if (Test-Path (Join-Path $repoCandidate 'powershell\HelixTui\HelixTui.psd1')) {
        $HelixTuiRoot = $repoCandidate
    } else {
        $HelixTuiRoot = 'D:\Projects\HELIX-Origin-Dev\repos\helix-tui'
    }
}
$moduleRoot = Join-Path $HelixTuiRoot 'powershell\HelixTui'
Import-Module (Join-Path $moduleRoot 'HelixTui.psd1') -Force -DisableNameChecking

Set-HelixTuiConfig -AppTitle 'Robocopy TUI' -DetailTitle 'JOB DETAILS' -ConsoleTitle 'ROBOCOPY' `
    -BottomLeft '[Up/Down] Select  [Enter] Run job  [Q] Quit'

$items = @(
    @{
        Id     = 'preview'
        Label  = 'Preview copy (robocopy /L)'
        Detail = @(
            'Dry run only: lists what would be copied, changes nothing.'
            ''
            "robocopy `"$script:RoboSource`" `"$script:RoboDestination`" /E /L"
        )
        Action = { param($item) Invoke-RobocopyPreview }
    }
    @{
        Id     = 'copy'
        Label  = 'Copy files (robocopy /E)'
        Detail = @(
            'Copies the whole source tree to the destination.'
            'Asks for confirmation first.'
            ''
            "robocopy `"$script:RoboSource`" `"$script:RoboDestination`" /E"
        )
        Action = {
            param($item)
            if (Read-TuiConfirmation -Prompt 'Copy source to destination?' -Detail $script:RoboDestination) {
                Invoke-RobocopyCopy
            } else {
                'Copy cancelled.'
            }
        }
    }
    @{
        Id     = 'mirror'
        Label  = 'Mirror folder (robocopy /MIR)'
        Detail = @(
            'WARNING: mirror deletes extra files in the destination'
            'so it matches the source exactly. Confirmation required.'
            ''
            "robocopy `"$script:RoboSource`" `"$script:RoboDestination`" /MIR"
        )
        Action = {
            param($item)
            if (Read-TuiConfirmation -Prompt 'Mirror source onto destination? Extra destination files WILL be deleted.' -Detail $script:RoboDestination) {
                Invoke-RobocopyMirror
            } else {
                'Mirror cancelled.'
            }
        }
    }
    @{
        Id     = 'clear'
        Label  = 'Clear destination folder'
        Detail = @(
            'Deletes everything inside the destination folder'
            '(the destination folder itself stays). Confirmation required.'
            ''
            "Destination: $script:RoboDestination"
        )
        Action = {
            param($item)
            if (Read-TuiConfirmation -Prompt 'Clear the destination folder contents?' -Detail $script:RoboDestination) {
                Clear-RobocopyDestination
            } else {
                'Clear cancelled.'
            }
        }
    }
)

$lastSelected = Invoke-HelixTui -Items $items
Clear-Host
if ($lastSelected) {
    Write-Host "Robocopy TUI exited. Last selected job: $($lastSelected.Label) [$($lastSelected.Id)]"
}
