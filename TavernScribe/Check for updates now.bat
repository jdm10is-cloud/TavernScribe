@echo off
rem Checks once for a new TavernScribe and installs it if there is one.
cd /d "%TEMP%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0updater.ps1"
