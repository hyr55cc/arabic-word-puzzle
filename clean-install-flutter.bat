@echo off
title Clean install Flutter
echo Starting clean install...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0clean-install-flutter.ps1"
echo.
echo Press any key to close.
pause >nul
