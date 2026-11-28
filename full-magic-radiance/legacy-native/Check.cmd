@echo off
if "%~1"=="" (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Manage.ps1" -Action Check
) else (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Manage.ps1" -Action Check -Game "%~1"
)
echo.
pause
