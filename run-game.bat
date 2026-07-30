@echo off
title Run Arabic Word Puzzle

echo ============================================
echo   Arabic Word Puzzle - Run in Chrome
echo ============================================
echo.

cd /d "%~dp0"

echo [1/4] Checking Flutter...
where flutter >nul 2>&1
if errorlevel 1 (
  echo.
  echo   ERROR: Flutter not found.
  echo.
  echo   If you just installed it, CLOSE this window and
  echo   every other Command Prompt, then run this file again.
  echo.
  echo   If you have not installed it yet, run install-flutter.bat first.
  echo.
  pause
  exit /b 1
)
echo   OK
echo.

echo [2/4] Generating platform files (first run only)...
call flutter create --org com.hith --project-name arabic_word_puzzle --platforms=web,android .
echo.

echo [3/4] Downloading packages...
call flutter pub get
if errorlevel 1 (
  echo.
  echo   ERROR: pub get failed. Check your internet connection.
  pause
  exit /b 1
)
echo.

echo [4/4] Launching in Chrome...
echo   First launch takes 1-3 minutes. Chrome opens automatically.
echo   Press Q in this window to stop the game.
echo.
call flutter run -d chrome

echo.
pause
