@echo off
setlocal
title LEETED R14 PRO wxr.on1 — Pro-Reboot
if exist "%~dp0dkz-cs2-pro-restore.ps1" (
  echo [*] Sicherung / Restore-Check vor Neustart...
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0dkz-cs2-pro-restore.ps1"
)
echo [OK] System startet in 10 Sekunden neu. Abbrechen mit: shutdown /a
shutdown /r /t 10 /c "LEETED R14 PRO wxr.on1 Reboot"
pause
