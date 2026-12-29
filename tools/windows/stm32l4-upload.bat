@echo off
setlocal DisableDelayedExpansion
rem Compatibility entry point for users calling the original batch file directly.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0dfu-progress.ps1" "%~1" "%~2" "%~3"
exit /b %errorlevel%
