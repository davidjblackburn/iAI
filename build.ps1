<#
.SYNOPSIS
    Build and test script for iAI module (modeled after iUtils style).

.DESCRIPTION
    Use this script during development to analyze, test, and prepare the module.
#>
[CmdletBinding()]
param(
    [switch]$Test,
    [switch]$Analyze,
    [switch]$All
)

$ModulePath = Join-Path $PSScriptRoot 'Modules' 'iAI'

if ($All -or $Analyze) {
    Write-Host "Running PSScriptAnalyzer..." -ForegroundColor Cyan
    $results = Invoke-ScriptAnalyzer -Path $ModulePath -Recurse -Severity Error,Warning
    if ($results) {
        $results | Format-Table -AutoSize
        throw "PSScriptAnalyzer found issues."
    } else {
        Write-Host "No issues found." -ForegroundColor Green
    }
}

if ($All -or $Test) {
    Write-Host "Running Pester tests..." -ForegroundColor Cyan
    if (-not (Get-Module -ListAvailable Pester)) {
        Install-Module Pester -Force -Scope CurrentUser -SkipPublisherCheck
    }
    Import-Module Pester -MinimumVersion 5.0
    $config = New-PesterConfiguration
    $config.Run.Path = Join-Path $PSScriptRoot 'Tests'
    $config.Output.Verbosity = 'Detailed'
    Invoke-Pester -Configuration $config
}

Write-Host "Build script completed." -ForegroundColor Green
