@echo off
title Create release signing key
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0create-keystore.ps1"
echo.
echo Press any key to close.
pause >nul
