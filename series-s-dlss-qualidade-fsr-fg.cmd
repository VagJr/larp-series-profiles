@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0larp-perfis\launch.ps1" -Profile "%~n0" %*
set "result=%errorlevel%"
if not "%result%"=="0" pause
exit /b %result%
