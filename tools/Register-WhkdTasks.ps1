#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Register the whkd scheduled tasks (replaces the manual setup and update_whkd_task.ps1).
.DESCRIPTION
    Deploys config/ via Install-WhkdConfig.ps1, then registers two tasks:

      Restart WHKD  - at logon, runs start_whkd.vbs (kill + start). Same as before.
      Ensure WHKD   - at logon and every 5 minutes, runs ensure_whkd.vbs, which
                      starts whkd only if it is not running (watchdog).

    Both run as the current user with highest privileges (as the original task
    did, so whkd can send hotkeys to elevated windows). Safe to re-run.
#>

$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'Install-WhkdConfig.ps1')

$cfg = Join-Path $env:USERPROFILE '.config\whkd'
Copy-Item (Join-Path (Split-Path $PSScriptRoot -Parent) 'config\ensure_whkd.vbs') $cfg -Force

$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -RunLevel Highest
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -Hidden -MultipleInstances IgnoreNew

# Restart WHKD: at logon
$restartAction = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument "`"$cfg\start_whkd.vbs`""
Register-ScheduledTask -TaskName 'Restart WHKD' -Action $restartAction -Trigger (New-ScheduledTaskTrigger -AtLogOn) -Principal $principal -Settings $settings -Force | Out-Null

# Ensure WHKD: at logon, then every 5 minutes
$ensureAction  = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument "`"$cfg\ensure_whkd.vbs`""
$ensureTrigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5)
Register-ScheduledTask -TaskName 'Ensure WHKD' -Action $ensureAction -Trigger $ensureTrigger -Principal $principal -Settings $settings -Force | Out-Null

Write-Host 'Registered: Restart WHKD (logon), Ensure WHKD (every 5 min).' -ForegroundColor Green
