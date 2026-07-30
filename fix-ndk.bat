@echo off
title Fix Android NDK
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fix-ndk.ps1"
echo.
echo Press any key to close.
pause >nul
