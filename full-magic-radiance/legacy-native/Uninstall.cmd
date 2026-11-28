@echo off
if "%~1"=="" (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Manage.ps1" -Action Uninstall
) else (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Manage.ps1" -Action Uninstall -Game "%~1"
)
echo.
pause
