@echo off
setlocal
title LEETED R14 PRO wxr.on1 — Clean ^& CS2 Start (App 730)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0dkz-cs2-clean-start.ps1" %*
exit /b %ERRORLEVEL%
