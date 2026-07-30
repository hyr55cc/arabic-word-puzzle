@echo off
title Run on Android phone

echo ============================================
echo   Arabic Word Puzzle - Run on your phone
echo ============================================
echo.

cd /d "%~dp0"

echo [1/3] Looking for connected devices...
echo.
call flutter devices
echo.
echo ============================================
echo   Do you see your phone in the list above?
echo.
echo   If NOT, check:
echo     1. USB cable is connected
echo     2. Developer options are ON
echo     3. USB debugging is ON
echo     4. You accepted the popup on the phone
echo        ("Allow USB debugging?")
echo ============================================
echo.
pause

echo.
echo [2/3] Preparing packages...
call flutter pub get
if errorlevel 1 (
  echo.
  echo   ERROR: pub get failed.
  pause
  exit /b 1
)
echo.

echo [3/3] Building and installing on your phone...
echo   First build takes 5-15 minutes. Later builds are much faster.
echo   Keep the phone unlocked and connected.
echo.
call flutter run

echo.
pause
