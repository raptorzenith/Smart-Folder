@echo off
if "%~1"=="" (
  powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0SmartFolder.ps1"
) else (
  powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0SmartFolder.ps1" -Command:"%~1"
)
exit /b %errorlevel%
