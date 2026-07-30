@echo off
title Install Flutter
echo Starting Flutter installer...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-flutter.ps1"
if errorlevel 1 (
  echo.
  echo The installer reported a problem. See the message above.
)
echo.
echo Window will stay open. Press any key to close.
pause >nul
