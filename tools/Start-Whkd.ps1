#Requires -Version 5.1
<#
.SYNOPSIS
    Start whkd on demand (no autostart). Safe to run when it is already running.
.PARAMETER Restart
    Stop a running whkd first, so a changed whkdrc is picked up.
.PARAMETER Stop
    Stop whkd and do nothing else.
#>
param([switch]$Restart, [switch]$Stop)

$running = Get-Process whkd -ErrorAction SilentlyContinue

if ($Stop -or $Restart) {
    if ($running) {
        $running | Stop-Process -Force
        $running | Wait-Process -Timeout 5 -ErrorAction SilentlyContinue
    }
    if ($Stop) { Write-Host 'whkd stopped.'; return }
    $running = $null
}

if ($running) { Write-Host 'whkd is already running.'; return }

if (-not (Test-Path "$env:USERPROFILE\.config\whkdrc")) {
    & (Join-Path $PSScriptRoot 'Install-WhkdConfig.ps1')
}
$exe = (Get-Command whkd -ErrorAction SilentlyContinue).Source
if (-not $exe) { $exe = "$env:ProgramFiles\whkd\bin\whkd.exe" }  # PATH not refreshed yet
if (-not (Test-Path $exe)) { Write-Error 'whkd is not installed (winget install LGUG2Z.whkd).'; return }
Start-Process $exe -WindowStyle Hidden
Write-Host 'whkd started.'
