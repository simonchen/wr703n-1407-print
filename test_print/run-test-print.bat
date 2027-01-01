@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0test-print.ps1" %*
pause
