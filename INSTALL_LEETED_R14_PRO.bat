@echo off
setlocal
title LEETED R14 PRO wxr.on1 — One-Click Fresh Install & Bootstrap

net session >nul 2>&1
if %errorLevel% neq 0 (
  echo [*] Administratorrechte anfordern...
  powershell.exe -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo ====================================================================
echo   LEETED R14 PRO wxr.on1 — Auto-Install ^& Self-Healing Bootstrap
echo ====================================================================
set "BS=%~dp0startup\BOOTSTRAP_LEETED.ps1"
if not exist "%BS%" set "BS=%~dp0scripts\BOOTSTRAP_LEETED.ps1"
if not exist "%BS%" (
  echo [ERR] BOOTSTRAP_LEETED.ps1 nicht gefunden!
  pause
  exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%BS%" -InstallToProgramFiles -ApplySystemState
if %errorLevel% neq 0 (
  echo [WARN] Bootstrap endete mit Code %errorLevel%
) else (
  echo [OK] Installation, CS2-CFG-Seed, Tasks, Firewall ^& System-State fertig!
)
schtasks /run /tn "DEVKiTZ_LEETED_wxr_on1_Admin_Boot" >nul 2>&1
echo [OK] LEETED R14 PRO wxr.on1 gestartet (Single-Instance Admin Task).
pause
