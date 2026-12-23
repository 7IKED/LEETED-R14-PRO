@echo off
chcp 65001 >nul
set PYTHONUTF8=1
python "%~dp0SYNC_NOTES_TO_CFG.py"
if errorlevel 1 (
  echo [FEHLER] Notes-Sync hat eine Warnung oder einen Fehler gemeldet.
  pause
  exit /b 1
)
echo [OK] 4-Ordner Notes erfolgreich nach user_notes_mirror.cfg gespiegelt (Staging + Live CS2)!
pause
