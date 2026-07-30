@echo off
title Fix Kotlin daemon
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fix-kotlin-daemon.ps1"
echo.
echo Press any key to close.
pause >nul
