@echo off
if "%~1"=="" (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Easy Setup.ps1"
) else (
 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Easy Setup.ps1" -Executable "%~1"
)
echo.
pause
