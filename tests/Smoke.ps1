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
    'Draw-ThreePane', 'Add-TuiConsoleLine', 'Reset-TuiFrame', 'Get-TuiGeometry',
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

$glyphs = Get-TuiGlyphs
Assert-True ($null -ne $glyphs) 'glyphs resolve'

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
