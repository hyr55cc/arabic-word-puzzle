@echo off
title Push changes to GitHub

echo ============================================
echo   Saving and uploading changes to GitHub
echo ============================================
echo.

cd /d "%~dp0"

echo [1/5] Clearing stale lock files...
if exist ".git\index.lock" del /f /q ".git\index.lock"
if exist ".git\HEAD.lock"  del /f /q ".git\HEAD.lock"
if exist ".git\config.lock" del /f /q ".git\config.lock"
for /r ".git\refs" %%f in (*.lock) do del /f /q "%%f" 2>nul
echo   OK
echo.

echo [2/5] Checking the connection to GitHub...
ping -n 2 github.com >nul 2>&1
if errorlevel 1 (
  echo.
  echo   NO INTERNET CONNECTION to github.com
  echo.
  echo   Check your Wi-Fi, and turn off any VPN, then run this again.
  echo   Test by opening https://github.com in your browser.
  echo.
  pause
  exit /b 1
)
echo   Connected
echo.

echo [3/5] Staging all changes...
git --no-pager add -A 2>nul
echo   OK
echo.

echo [4/5] Saving a commit...
git --no-pager rm -r --cached android/.kotlin >nul 2>&1
git --no-pager commit -q -m "Add GitHub Actions release build, performance and touch fixes, rename to Huroof Basma"
git --no-pager log --oneline -1
echo.

echo [5/5] Uploading to GitHub...
echo   A sign-in window may appear. Sign in there.
echo.
git --no-pager push origin main
if errorlevel 1 goto :failed

echo.
echo ============================================
echo   SUCCESS
echo ============================================
echo.
echo Next: open the Actions tab
echo   https://github.com/hyr55cc/arabic-word-puzzle/actions
echo.
echo You should now see "Build Release AAB" in the left sidebar.
echo.
goto :done

:failed
echo.
echo ============================================
echo   FAILED - copy the message above for help
echo ============================================

:done
echo.
pause
