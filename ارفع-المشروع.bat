@echo off
title Upload to GitHub

echo.
echo ============================================
echo   Upload project to GitHub
echo   github.com/hyr55cc/arabic-word-puzzle
echo ============================================
echo.
echo Everything is ready. A GitHub sign-in window
echo will open. Sign in there to finish.
echo.
pause

cd /d "%~dp0"

git push -u origin main

echo.
if %errorlevel%==0 (
  echo ============================================
  echo   SUCCESS
  echo   https://github.com/hyr55cc/arabic-word-puzzle
  echo ============================================
) else (
  echo ============================================
  echo   NOT UPLOADED. Common causes:
  echo   1. Git not installed - get it from git-scm.com
  echo   2. Sign-in window was not completed
  echo   Run this file again after fixing.
  echo ============================================
)

echo.
pause
