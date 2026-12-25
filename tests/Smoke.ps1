<#
.SYNOPSIS
    HELIX TUI PowerShell smoke test (non-interactive):
    imports the module under Windows PowerShell 5.1 / pwsh 7+,
    verifies the exported engine surface, geometry math, and that
    the demo script parses. Run: powershell -File .\tests\Smoke.ps1
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$manifest = Join-Path $repoRoot 'powershell\HelixTui\HelixTui.psd1'

$failures = @()
function Assert-True([bool]$Condition, [string]$Name) {
    if ($Condition) { Write-Host "PASS $Name" }
    else { $script:failures += $Name; Write-Host "FAIL $Name" }
}

Import-Module $manifest -Force -DisableNameChecking
$mod = Get-Module HelixTui
Assert-True ($null -ne $mod) 'module imports'

$required = @(
    'Get-HelixTuiConfig', 'Set-HelixTuiConfig', 'Reset-HelixTuiConfig', 'Import-HelixTuiConfig',
    'Invoke-HelixTui', 'ConvertTo-HelixTuiItem',
    'Draw-ThreePane', 'Add-TuiConsoleLine', 'Reset-TuiFrame', 'Set-TuiCursorVisible', 'Get-TuiGeometry',
    'Read-TuiKey', 'Read-TuiConfirmation', 'Read-TuiTextInput',
    'Invoke-TuiMultiSelectList', 'Show-FolderPickerDialog', 'Get-TuiRightText',
    'Get-TuiGlyphs', 'Wrap-TextLines'
)
foreach ($name in $required) {
    Assert-True ($null -ne (Get-Command $name -ErrorAction SilentlyContinue)) "exports $name"
}

$geo = Get-TuiGeometry -TermWidth 120 -TermHeight 40
Assert-True ($geo.ContentW -gt 0 -and $geo.ListWidth -gt 0 -and $geo.DetailWidth -gt 0) 'geometry positive dims'
Assert-True (($geo.ListWidth + 1 + $geo.DetailWidth) -eq $geo.ContentW) 'geometry panes sum to content width'

# Configuration: defaults, Set-, JSON import, Reset-.
$defaults = Reset-HelixTuiConfig
Assert-True ([Math]::Abs([double]$defaults.ListRatio - 0.38) -lt 0.001) 'config default ListRatio'
Set-HelixTuiConfig -ListRatio 0.5 -DetailTitle 'SMOKE' | Out-Null
$geoWide = Get-TuiGeometry -TermWidth 120 -TermHeight 40
Assert-True ($geoWide.ListWidth -eq 59) 'config ListRatio drives geometry'
Assert-True ((Get-HelixTuiConfig).DetailTitle -eq 'SMOKE') 'config DetailTitle set'
$tmpJson = Join-Path $PSScriptRoot 'smoke-config.tmp.json'
try {
    Set-Content -LiteralPath $tmpJson -Value '{"MinWidth": 42, "ConsoleTitle": "LOG"}' -Encoding UTF8
    Import-HelixTuiConfig -Path $tmpJson | Out-Null
    $imported = Get-HelixTuiConfig
    Assert-True ($imported.MinWidth -eq 42 -and $imported.ConsoleTitle -eq 'LOG') 'config JSON import'
} finally {
    Remove-Item -LiteralPath $tmpJson -Force -ErrorAction SilentlyContinue
}
$reset = Reset-HelixTuiConfig
Assert-True ($reset.DetailTitle -eq 'DETAILS & STATUS' -and $reset.MinWidth -eq 60) 'config reset restores defaults'

# Items: entries load into the TUI config and normalize to items.
Set-HelixTuiConfig -Items @(
    @{ Id = 'one'; Label = 'First'; Detail = @('Line 1', 'Line 2'); Action = { param($item) "ran $($item.Id)" } }
    'Second plain'
) | Out-Null
$loadedItems = @((Get-HelixTuiConfig).Items)
Assert-True ($loadedItems.Count -eq 2) 'config Items loaded'
$normalized = ConvertTo-HelixTuiItem -Item $loadedItems[0]
Assert-True ($normalized.Id -eq 'one' -and $normalized.Label -eq 'First' -and $normalized.DetailLines.Count -eq 2 -and $normalized.Action -is [scriptblock]) 'item normalization (hashtable+action)'
$plain = ConvertTo-HelixTuiItem -Item 'Just a label'
Assert-True ($plain.Label -eq 'Just a label' -and $plain.Id -eq 'Just a label' -and $null -eq $plain.Action) 'item normalization (string)'
$tmpItemsJson = Join-Path $PSScriptRoot 'smoke-items.tmp.json'
try {
    Set-Content -LiteralPath $tmpItemsJson -Value '{"Items": [{"Id": "json1", "Label": "From JSON", "Detail": "JSON detail"}]}' -Encoding UTF8
    Import-HelixTuiConfig -Path $tmpItemsJson | Out-Null
    $jsonItems = @((Get-HelixTuiConfig).Items)
    Assert-True ($jsonItems.Count -eq 1 -and $jsonItems[0].Label -eq 'From JSON') 'config JSON Items import'
} finally {
    Remove-Item -LiteralPath $tmpItemsJson -Force -ErrorAction SilentlyContinue
}
$null = Reset-HelixTuiConfig
Assert-True (@((Get-HelixTuiConfig).Items).Count -eq 0) 'config reset clears Items'

$glyphs = Get-TuiGlyphs
Assert-True ($null -ne $glyphs) 'glyphs resolve'

# VT escape coalescing map (PS 5.1 + WT VT-input fragmentation).
Assert-True ((ConvertTo-TuiKeyFromEscape 'A').Key -eq [ConsoleKey]::UpArrow) 'escape map A=Up'
Assert-True ((ConvertTo-TuiKeyFromEscape 'C').Key -eq [ConsoleKey]::RightArrow) 'escape map C=Right'
Assert-True ((ConvertTo-TuiKeyFromEscape '5~').Key -eq [ConsoleKey]::PageUp) 'escape map 5~=PageUp'
Assert-True ($null -eq (ConvertTo-TuiKeyFromEscape 'Z')) 'escape map unknown=null'

# Cursor toggle must never throw (redirected hosts included).
Set-TuiCursorVisible $false
Set-TuiCursorVisible $true
Assert-True $true 'Set-TuiCursorVisible no-throw'

$demo = Join-Path $repoRoot 'examples\ThreePane-Demo.ps1'
$tokens = $null; $errors = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile($demo, [ref]$tokens, [ref]$errors)
Assert-True ($errors.Count -eq 0) 'demo parses'

if ($failures.Count -gt 0) {
    Write-Host "SMOKE FAIL ($($failures.Count)): $($failures -join ', ')"
    exit 1
}
Write-Host 'SMOKE PASS'
exit 0
