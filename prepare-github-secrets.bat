@echo off
title Prepare GitHub secrets
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0prepare-github-secrets.ps1"
