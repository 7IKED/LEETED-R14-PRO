@echo off
setlocal
title LEETED R14 PRO wxr.on1 — Pro-Gamer Reboot
if exist "%~dp0dkz-cs2-pro-restore.ps1" (
  echo [*] Pro-Gamer Zustand sichern ^& Bootstrap pruefen vor Neustart...
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0dkz-cs2-pro-restore.ps1" -RebootNow
  if %errorLevel% neq 0 (
    echo [WARN] Restore-Exit %errorLevel% — starte sicheren Neustart in 10s...
    shutdown.exe /r /t 10 /c "LEETED R14 PRO wxr.on1 Gamer-Reboot (Abbrechen: shutdown /a)"
  )
) else (
  shutdown.exe /r /t 10 /c "LEETED R14 PRO wxr.on1 Gamer-Reboot (Abbrechen: shutdown /a)"
)
echo [OK] Gamer-Reboot geplant. Abbrechen mit: shutdown /a
