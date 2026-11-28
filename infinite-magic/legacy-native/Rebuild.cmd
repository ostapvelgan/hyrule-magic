@echo off
if "%~1"=="" (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Manage.ps1" -Action Rebuild
) else (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Manage.ps1" -Action Rebuild -Game "%~1"
)
echo.
pause
