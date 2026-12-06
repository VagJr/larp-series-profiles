@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0larp-perfis\nv-profile.ps1" -MB 2048 %*
set "result=%errorlevel%"
if not "%result%"=="0" pause
exit /b %result%
