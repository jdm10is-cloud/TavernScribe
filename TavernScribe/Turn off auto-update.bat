@echo off
rem Stops checking for TavernScribe updates when Windows starts.
cd /d "%TEMP%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0updater.ps1" -Off
