@echo off
rem From now on, TavernScribe checks for a new version each time Windows starts.
cd /d "%TEMP%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0updater.ps1" -On
