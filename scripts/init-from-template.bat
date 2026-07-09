@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0init-from-template.ps1" %*
exit /b %ERRORLEVEL%
