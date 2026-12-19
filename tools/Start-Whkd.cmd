@echo off
rem Double-click launcher: starts whkd on demand. Use "Start-Whkd.cmd -Stop" to stop it.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Start-Whkd.ps1" %*
