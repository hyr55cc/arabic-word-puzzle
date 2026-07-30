@echo off
title Upgrade Flutter

echo ============================================
echo   Upgrading Flutter to the latest stable
echo ============================================
echo.

echo Flutter location:
where flutter
echo.

echo Current version:
call flutter --version
echo.

echo ============================================
echo   Upgrading now. This takes 5-15 minutes.
echo   Do not close this window.
echo ============================================
echo.

call flutter channel stable
call flutter upgrade --force

echo.
echo ============================================
echo   New version:
echo ============================================
call flutter --version
echo.

echo If the version above shows Dart 3.6 or newer,
echo you are ready. Close this window and run run-game.bat
echo.
pause
