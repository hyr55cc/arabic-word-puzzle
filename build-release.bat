@echo off
title Build release AAB for Google Play

echo ============================================
echo   Building release bundle for Google Play
echo ============================================
echo.

cd /d "%~dp0"

if not exist "android\key.properties" (
  echo   ERROR: no signing key found.
  echo.
  echo   Run create-keystore.bat first.
  echo   Google Play rejects apps signed with the debug key.
  echo.
  pause
  exit /b 1
)
echo Signing key: found
echo.

echo [1/3] Cleaning old build output...
call flutter clean
echo.

echo [2/3] Getting packages...
call flutter pub get
if errorlevel 1 (
  echo   ERROR: pub get failed.
  pause
  exit /b 1
)
echo.

echo [3/3] Building app bundle (5-15 minutes)...
echo.
call flutter build appbundle --release
if errorlevel 1 (
  echo.
  echo   BUILD FAILED. Copy the error above and send it for help.
  pause
  exit /b 1
)

echo.
echo ============================================
echo   SUCCESS
echo ============================================
echo.
echo Your upload file is here:
echo   build\app\outputs\bundle\release\app-release.aab
echo.
echo Upload that file in Play Console.
echo.

explorer "build\app\outputs\bundle\release"

pause
