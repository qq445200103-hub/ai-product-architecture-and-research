@echo off
chcp 65001 >nul
title XIAOCHALING - Development Runner
color 07
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Run.ps1"
echo.
pause
