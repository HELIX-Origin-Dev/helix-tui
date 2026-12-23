<#
.SYNOPSIS
    HELIX TUI test entry point (org PowerShell pattern): runs the
    non-interactive smoke test and propagates its exit code.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'Smoke.ps1')
exit $LASTEXITCODE
