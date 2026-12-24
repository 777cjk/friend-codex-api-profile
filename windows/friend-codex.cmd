@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0friend-codex.ps1" %*
exit /b %ERRORLEVEL%
