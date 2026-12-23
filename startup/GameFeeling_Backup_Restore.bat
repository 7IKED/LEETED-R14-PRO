@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion
title LEETED(TM) Game-Feeling Backup ^& Restore v1.33.7.008

set "ROOT=%USERPROFILE%\Documents\LEETED_BACKUPS"
set "SNAPROOT=%ROOT%\Snapshots"
set "LATEST=%ROOT%\LATEST"
set "RESTOREDIR=%ROOT%\RESTORE"
set "RESTOREBAT=%RESTOREDIR%\RESTORE_ALL.bat"

set "CS2_LIVE_CFG=C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
set "STEAM_730_CFG=C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg"
set "SETUP_PROFILES=C:\DEVKiTZ\04_SYSTEM\LEETED_USER_VAULTS\SETUP_PROFILES.json"

if not exist "%ROOT%" mkdir "%ROOT%"
if not exist "%SNAPROOT%" mkdir "%SNAPROOT%"
if not exist "%LATEST%" mkdir "%LATEST%"
if not exist "%RESTOREDIR%" mkdir "%RESTOREDIR%"

if /i "%~1"=="--gen-restore" goto :CMD_GEN_RESTORE
if /i "%~1"=="--fast" goto :CMD_FAST

:MENU
cls
echo ============================================================================
echo   LΞΞ7ΞÐ™ GAME-FEELING BACKUP ^& RESTORE VAULT  (v1.33.7.008)
echo ============================================================================
echo   Vault-Pfad : %ROOT%
echo   Snapshots  : %SNAPROOT%
echo   Latest     : %LATEST%
echo   Restore    : %RESTOREBAT%
echo ============================================================================
echo.
echo   [1] Voll-Registry sichern (HKLM\SYSTEM, SOFTWARE, HARDWARE, HKCU, HKU\.DEFAULT)
echo   [2] Netcode / TCP-IP sichern (Tcpip, Tcpip6, AFD, MMCSS + netsh IST-Werte)
echo   [3] Mouse sichern (HKCU Mouse, mouclass, mouhid, Desktop)
echo   [4] Game-Feeling sichern (PriorityControl, MM, Kernel, MMCSS, GPU, GameBar, Power)
echo   [5] ALLES sichern (1 + 2 + 3 + 4 + 9 -> Snapshot + LATEST + RESTORE_ALL.bat)
echo   [6] EIGENEN MOUSEFIX erstellen (Werte.txt + Apply_^<Name^>.bat + .reg)
echo   [7] RESTORE_ALL.bat generieren (Selektiv + Voll-Hive mit Doppel-Bestaetigung)
echo   [8] Restore jetzt ausfuehren (startet RESTORE\RESTORE_ALL.bat)
echo   [9] CS2 Live CFG, Steam 52645\730\local\cfg, SETUP_PROFILES.json ^& LEETED Reg
echo   [0] Beenden
echo.
set "CH="
set /p "CH=Auswahl [0-9]: "

if "%CH%"=="1" goto :ACT_1
if "%CH%"=="2" goto :ACT_2
if "%CH%"=="3" goto :ACT_3
if "%CH%"=="4" goto :ACT_4
if "%CH%"=="5" goto :ACT_5
if "%CH%"=="6" goto :ACT_6
if "%CH%"=="7" goto :ACT_7
if "%CH%"=="8" goto :ACT_8
if "%CH%"=="9" goto :ACT_9
if "%CH%"=="0" goto :EOF
goto :MENU

:NEW_STAMP
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format 'yyyyMMdd_HHmmss'"`) do set "STAMP=%%T"
if "%STAMP%"=="" set "STAMP=manual_backup"
set "SNAP=%SNAPROOT%\%STAMP%"
mkdir "%SNAP%" 2>nul
goto :EOF

:ENSURE_SUBS
for %%D in (Registry Mouse Netcode GameFeeling CS2_CFG) do (
  if not exist "%SNAP%\%%D" mkdir "%SNAP%\%%D"
  if not exist "%LATEST%\%%D" mkdir "%LATEST%\%%D"
)
goto :EOF

:DO_REGISTRY
echo [*] Exportiere Full Registry Hives nach "%SNAP%\Registry" ...
reg export "HKLM\SYSTEM" "%SNAP%\Registry\HKLM_SYSTEM.reg" /y >nul 2>&1 || echo [!] HKLM\SYSTEM Hinweis: Admin-Rechte fuer volle Schreib-/Leserechte empfohlen.
reg export "HKLM\SOFTWARE" "%SNAP%\Registry\HKLM_SOFTWARE.reg" /y >nul 2>&1 || echo [!] HKLM\SOFTWARE teilweise uebersprungen (Admin-Rechte).
reg export "HKLM\HARDWARE" "%SNAP%\Registry\HKLM_HARDWARE.reg" /y >nul 2>&1 || echo [!] HKLM\HARDWARE teilweise uebersprungen (Admin-Rechte).
reg export "HKCU" "%SNAP%\Registry\HKCU.reg" /y >nul 2>&1
reg export "HKU\.DEFAULT" "%SNAP%\Registry\HKU_DEFAULT.reg" /y >nul 2>&1
xcopy "%SNAP%\Registry\*" "%LATEST%\Registry\" /E /I /Y /Q >nul 2>&1
echo [OK] Registry-Bereich abgeschlossen.
goto :EOF

:DO_NETCODE
echo [*] Exportiere Netcode / TCP-IP nach "%SNAP%\Netcode" ...
reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "%SNAP%\Netcode\Tcpip_Parameters.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" "%SNAP%\Netcode\Tcpip6_Parameters.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters" "%SNAP%\Netcode\AFD_Parameters.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "%SNAP%\Netcode\Multimedia_SystemProfile.reg" /y >nul 2>&1

(
  echo ============================================================================
  echo LEETED NETCODE IST-WERTE - %DATE% %TIME%
  echo ============================================================================
  echo --- netsh int tcp show global ---
  netsh int tcp show global
  echo.
  echo --- netsh int tcp show supplemental ---
  netsh int tcp show supplemental
  echo.
  echo --- netsh int ip show global ---
  netsh int ip show global
  echo.
  echo --- netsh int ipv4 show subinterfaces ---
  netsh int ipv4 show subinterfaces
) > "%SNAP%\Netcode\IST-Werte.txt" 2>&1
xcopy "%SNAP%\Netcode\*" "%LATEST%\Netcode\" /E /I /Y /Q >nul 2>&1
echo [OK] Netcode-Bereich abgeschlossen.
goto :EOF

:DO_MOUSE
echo [*] Exportiere Mouse-Keys nach "%SNAP%\Mouse" ...
reg export "HKCU\Control Panel\Mouse" "%SNAP%\Mouse\HKCU_Mouse.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" "%SNAP%\Mouse\HKLM_mouclass_Parameters.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" "%SNAP%\Mouse\HKLM_mouhid_Parameters.reg" /y >nul 2>&1
reg export "HKCU\Control Panel\Desktop" "%SNAP%\Mouse\HKCU_Desktop.reg" /y >nul 2>&1
xcopy "%SNAP%\Mouse\*" "%LATEST%\Mouse\" /E /I /Y /Q >nul 2>&1
echo [OK] Mouse-Bereich abgeschlossen.
goto :EOF

:DO_GAMEFEELING
echo [*] Exportiere Game-Feeling Keys nach "%SNAP%\GameFeeling" ...
reg export "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "%SNAP%\GameFeeling\PriorityControl.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "%SNAP%\GameFeeling\Memory_Management.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "%SNAP%\GameFeeling\SessionManager_kernel.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "%SNAP%\GameFeeling\MMCSS.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" "%SNAP%\GameFeeling\MMCSS_Tasks_Games.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "%SNAP%\GameFeeling\GraphicsDrivers.reg" /y >nul 2>&1
reg export "HKCU\System\GameConfigStore" "%SNAP%\GameFeeling\HKCU_GameConfigStore.reg" /y >nul 2>&1
reg export "HKCU\Software\Microsoft\GameBar" "%SNAP%\GameFeeling\HKCU_GameBar.reg" /y >nul 2>&1
powercfg /getactivescheme > "%SNAP%\GameFeeling\powercfg_activescheme.txt" 2>&1
xcopy "%SNAP%\GameFeeling\*" "%LATEST%\GameFeeling\" /E /I /Y /Q >nul 2>&1
echo [OK] Game-Feeling-Bereich abgeschlossen.
goto :EOF

:DO_CS2CFG
echo [*] Sichere CS2 Live CFG, Steam 52645\730\local\cfg, SETUP_PROFILES.json ^& HKCU\Software\LEETED ...
if exist "%CS2_LIVE_CFG%" (
  if not exist "%SNAP%\CS2_CFG\csgo_cfg" mkdir "%SNAP%\CS2_CFG\csgo_cfg"
  xcopy "%CS2_LIVE_CFG%\*" "%SNAP%\CS2_CFG\csgo_cfg\" /E /I /Y /Q >nul 2>&1
)
if exist "%STEAM_730_CFG%" (
  if not exist "%SNAP%\CS2_CFG\steam_730_local_cfg" mkdir "%SNAP%\CS2_CFG\steam_730_local_cfg"
  xcopy "%STEAM_730_CFG%\*" "%SNAP%\CS2_CFG\steam_730_local_cfg\" /E /I /Y /Q >nul 2>&1
)
if exist "%SETUP_PROFILES%" (
  copy /Y "%SETUP_PROFILES%" "%SNAP%\CS2_CFG\SETUP_PROFILES.json" >nul 2>&1
)
reg export "HKCU\Software\LEETED" "%SNAP%\CS2_CFG\HKCU_LEETED.reg" /y >nul 2>&1
xcopy "%SNAP%\CS2_CFG\*" "%LATEST%\CS2_CFG\" /E /I /Y /Q >nul 2>&1
echo [OK] CS2_CFG-Bereich abgeschlossen.
goto :EOF

:DO_MOUSEFIX
set "FIXNAME="
set /p "FIXNAME=Name fuer MouseFix (Enter = LEETED_1to1): "
if "%FIXNAME%"=="" set "FIXNAME=LEETED_1to1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $fn=('%FIXNAME%' -replace '[^A-Za-z0-9_\-]','_'); if(-not $fn){$fn='LEETED_1to1'}; $root=Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'LEETED_BACKUPS'; $dir=Join-Path $root ('MouseFix_'+$fn); New-Item -ItemType Directory -Path $dir -Force|Out-Null; $m=Get-ItemProperty 'HKCU:\Control Panel\Mouse'; $xHex=([BitConverter]::ToString([byte[]]$m.SmoothMouseXCurve)-replace'-',',').ToLower(); $yHex=([BitConverter]::ToString([byte[]]$m.SmoothMouseYCurve)-replace'-',',').ToLower(); $werte=@('LEETED MOUSEFIX WERTE: '+$fn,'Date: '+(Get-Date -Format 's'),'MouseSensitivity = '+$m.MouseSensitivity,'MouseSpeed       = '+$m.MouseSpeed,'MouseThreshold1  = '+$m.MouseThreshold1,'MouseThreshold2  = '+$m.MouseThreshold2,'SmoothMouseXCurve= '+$xHex,'SmoothMouseYCurve= '+$yHex); [IO.File]::WriteAllLines((Join-Path $dir 'Werte.txt'),$werte,(New-Object System.Text.UTF8Encoding($false))); $regTxt=@('Windows Registry Editor Version 5.00','','[HKEY_CURRENT_USER\Control Panel\Mouse]','\"MouseSensitivity\"=\"'+$m.MouseSensitivity+'\"','\"MouseSpeed\"=\"'+$m.MouseSpeed+'\"','\"MouseThreshold1\"=\"'+$m.MouseThreshold1+'\"','\"MouseThreshold2\"=\"'+$m.MouseThreshold2+'\"','\"SmoothMouseXCurve\"=hex:'+$xHex,'\"SmoothMouseYCurve\"=hex:'+$yHex,'','[HKEY_USERS\.DEFAULT\Control Panel\Mouse]','\"MouseSensitivity\"=\"'+$m.MouseSensitivity+'\"','\"MouseSpeed\"=\"'+$m.MouseSpeed+'\"','\"MouseThreshold1\"=\"'+$m.MouseThreshold1+'\"','\"MouseThreshold2\"=\"'+$m.MouseThreshold2+'\"','\"SmoothMouseXCurve\"=hex:'+$xHex,'\"SmoothMouseYCurve\"=hex:'+$yHex,''); [IO.File]::WriteAllLines((Join-Path $dir ($fn+'.reg')),$regTxt,(New-Object System.Text.UnicodeEncoding($false,$true))); $batTxt=@('@echo off','chcp 65001 >nul','echo [*] Wende MouseFix '+$fn+' an...','reg import \"%%~dp0'+$fn+'.reg\"','rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True','echo [OK] MouseFix '+$fn+' angewendet.','pause'); [IO.File]::WriteAllLines((Join-Path $dir ('Apply_'+$fn+'.bat')),$batTxt,(New-Object System.Text.UTF8Encoding($false))); Write-Host ('[OK] MouseFix erstellt in: '+$dir)"
goto :EOF

:DO_GEN_RESTORE
echo [*] Generiere "%RESTOREBAT%" ...
(
  echo @echo off
  echo chcp 65001 ^>nul
  echo setlocal EnableExtensions
  echo title LEETED^(TM^) RESTORE_ALL - Game-Feeling Recovery
  echo.
  echo set "ROOT=%%USERPROFILE%%\Documents\LEETED_BACKUPS"
  echo set "LATEST=%%ROOT%%\LATEST"
  echo set "CS2_LIVE_CFG=C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
  echo set "STEAM_730_CFG=C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg"
  echo set "SETUP_PROFILES=C:\DEVKiTZ\04_SYSTEM\LEETED_USER_VAULTS\SETUP_PROFILES.json"
  echo.
  echo :R_MENU
  echo cls
  echo echo ============================================================================
  echo echo   LΞΞ7ΞÐ™ RESTORE_ALL - WIEDERHERSTELLUNG AUS LATEST
  echo echo ============================================================================
  echo echo   Quelle: "%%LATEST%%"
  echo echo ============================================================================
  echo echo   [1] Selektiv: Netcode / TCP-IP wiederherstellen ^(Admin empfohlen^)
  echo echo   [2] Selektiv: Mouse-Einstellungen wiederherstellen
  echo echo   [3] Selektiv: Game-Feeling ^(MMCSS/Priority/GameBar^) wiederherstellen
  echo echo   [4] Selektiv: CS2 CFG, Steam 730 CFG, SETUP_PROFILES ^& HKCU\Software\LEETED
  echo echo   [5] Selektiv: ALLES oben ^(1 + 2 + 3 + 4, ohne Full-Hive^)
  echo echo   [6] VOLL-HIVE RESTORE ^(HKLM\SYSTEM, SOFTWARE, HKCU, HKU\.DEFAULT^) [VORSICHT!]
  echo echo   [0] Abbrechen
  echo echo.
  echo set "RC="
  echo set /p "RC=Restore-Auswahl [0-6]: "
  echo if "%%RC%%"=="1" goto :R_NETCODE
  echo if "%%RC%%"=="2" goto :R_MOUSE
  echo if "%%RC%%"=="3" goto :R_GAMEFEELING
  echo if "%%RC%%"=="4" goto :R_CS2CFG
  echo if "%%RC%%"=="5" goto :R_SELECTIVE_ALL
  echo if "%%RC%%"=="6" goto :R_FULL_HIVE
  echo if "%%RC%%"=="0" goto :EOF
  echo goto :R_MENU
  echo.
  echo :R_NETCODE
  echo echo [*] Importiere Netcode Registry-Backups...
  echo if exist "%%LATEST%%\Netcode\Tcpip_Parameters.reg" reg import "%%LATEST%%\Netcode\Tcpip_Parameters.reg"
  echo if exist "%%LATEST%%\Netcode\Tcpip6_Parameters.reg" reg import "%%LATEST%%\Netcode\Tcpip6_Parameters.reg"
  echo if exist "%%LATEST%%\Netcode\AFD_Parameters.reg" reg import "%%LATEST%%\Netcode\AFD_Parameters.reg"
  echo if exist "%%LATEST%%\Netcode\Multimedia_SystemProfile.reg" reg import "%%LATEST%%\Netcode\Multimedia_SystemProfile.reg"
  echo echo [OK] Netcode-Restore abgeschlossen.
  echo if "%%RC%%"=="5" goto :R_MOUSE
  echo pause
  echo goto :R_MENU
  echo.
  echo :R_MOUSE
  echo echo [*] Importiere Mouse Registry-Backups...
  echo if exist "%%LATEST%%\Mouse\HKCU_Mouse.reg" reg import "%%LATEST%%\Mouse\HKCU_Mouse.reg"
  echo if exist "%%LATEST%%\Mouse\HKLM_mouclass_Parameters.reg" reg import "%%LATEST%%\Mouse\HKLM_mouclass_Parameters.reg"
  echo if exist "%%LATEST%%\Mouse\HKLM_mouhid_Parameters.reg" reg import "%%LATEST%%\Mouse\HKLM_mouhid_Parameters.reg"
  echo if exist "%%LATEST%%\Mouse\HKCU_Desktop.reg" reg import "%%LATEST%%\Mouse\HKCU_Desktop.reg"
  echo rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True
  echo echo [OK] Mouse-Restore abgeschlossen.
  echo if "%%RC%%"=="5" goto :R_GAMEFEELING
  echo pause
  echo goto :R_MENU
  echo.
  echo :R_GAMEFEELING
  echo echo [*] Importiere Game-Feeling Registry-Backups...
  echo if exist "%%LATEST%%\GameFeeling\PriorityControl.reg" reg import "%%LATEST%%\GameFeeling\PriorityControl.reg"
  echo if exist "%%LATEST%%\GameFeeling\Memory_Management.reg" reg import "%%LATEST%%\GameFeeling\Memory_Management.reg"
  echo if exist "%%LATEST%%\GameFeeling\SessionManager_kernel.reg" reg import "%%LATEST%%\GameFeeling\SessionManager_kernel.reg"
  echo if exist "%%LATEST%%\GameFeeling\MMCSS.reg" reg import "%%LATEST%%\GameFeeling\MMCSS.reg"
  echo if exist "%%LATEST%%\GameFeeling\MMCSS_Tasks_Games.reg" reg import "%%LATEST%%\GameFeeling\MMCSS_Tasks_Games.reg"
  echo if exist "%%LATEST%%\GameFeeling\GraphicsDrivers.reg" reg import "%%LATEST%%\GameFeeling\GraphicsDrivers.reg"
  echo if exist "%%LATEST%%\GameFeeling\HKCU_GameConfigStore.reg" reg import "%%LATEST%%\GameFeeling\HKCU_GameConfigStore.reg"
  echo if exist "%%LATEST%%\GameFeeling\HKCU_GameBar.reg" reg import "%%LATEST%%\GameFeeling\HKCU_GameBar.reg"
  echo echo [OK] Game-Feeling-Restore abgeschlossen.
  echo if "%%RC%%"=="5" goto :R_CS2CFG
  echo pause
  echo goto :R_MENU
  echo.
  echo :R_CS2CFG
  echo echo [*] Stelle CS2 CFG, Steam 730 CFG, SETUP_PROFILES.json ^& HKCU\Software\LEETED wieder her...
  echo if exist "%%LATEST%%\CS2_CFG\csgo_cfg" xcopy "%%LATEST%%\CS2_CFG\csgo_cfg\*" "%%CS2_LIVE_CFG%%\" /E /I /Y /Q
  echo if exist "%%LATEST%%\CS2_CFG\steam_730_local_cfg" xcopy "%%LATEST%%\CS2_CFG\steam_730_local_cfg\*" "%%STEAM_730_CFG%%\" /E /I /Y /Q
  echo if exist "%%LATEST%%\CS2_CFG\SETUP_PROFILES.json" copy /Y "%%LATEST%%\CS2_CFG\SETUP_PROFILES.json" "%%SETUP_PROFILES%%"
  echo if exist "%%LATEST%%\CS2_CFG\HKCU_LEETED.reg" reg import "%%LATEST%%\CS2_CFG\HKCU_LEETED.reg"
  echo echo [OK] CS2_CFG-Restore abgeschlossen.
  echo pause
  echo goto :R_MENU
  echo.
  echo :R_SELECTIVE_ALL
  echo goto :R_NETCODE
  echo.
  echo :R_FULL_HIVE
  echo echo.
  echo echo [WARNUNG] VOLL-HIVE RESTORE ueberschreibt SYSTEM, SOFTWARE, HKCU und HKU\.DEFAULT!
  echo set "C1="
  echo set /p "C1=Bestaetigung 1/2 - Fortfahren? [J/N]: "
  echo if /i not "%%C1%%"=="J" goto :R_MENU
  echo set "C2="
  echo set /p "C2=Bestaetigung 2/2 - Tippe exakt RESTORE zum Ausfuehren: "
  echo if not "%%C2%%"=="RESTORE" goto :R_MENU
  echo echo [*] Importiere Full-Hive Backups...
  echo if exist "%%LATEST%%\Registry\HKCU.reg" reg import "%%LATEST%%\Registry\HKCU.reg"
  echo if exist "%%LATEST%%\Registry\HKU_DEFAULT.reg" reg import "%%LATEST%%\Registry\HKU_DEFAULT.reg"
  echo if exist "%%LATEST%%\Registry\HKLM_SYSTEM.reg" reg import "%%LATEST%%\Registry\HKLM_SYSTEM.reg"
  echo if exist "%%LATEST%%\Registry\HKLM_SOFTWARE.reg" reg import "%%LATEST%%\Registry\HKLM_SOFTWARE.reg"
  echo echo [OK] Voll-Hive Restore beendet. Neustart empfohlen.
  echo pause
  echo goto :R_MENU
) > "%RESTOREBAT%"
echo [OK] RESTORE_ALL.bat erstellt: "%RESTOREBAT%"
goto :EOF

:ACT_1
call :NEW_STAMP
call :ENSURE_SUBS
call :DO_REGISTRY
pause
goto :MENU

:ACT_2
call :NEW_STAMP
call :ENSURE_SUBS
call :DO_NETCODE
pause
goto :MENU

:ACT_3
call :NEW_STAMP
call :ENSURE_SUBS
call :DO_MOUSE
pause
goto :MENU

:ACT_4
call :NEW_STAMP
call :ENSURE_SUBS
call :DO_GAMEFEELING
pause
goto :MENU

:ACT_5
call :NEW_STAMP
call :ENSURE_SUBS
call :DO_REGISTRY
call :DO_NETCODE
call :DO_MOUSE
call :DO_GAMEFEELING
call :DO_CS2CFG
call :DO_GEN_RESTORE
echo.
echo [FERTIG] Komplett-Snapshot erstellt: "%SNAP%"
pause
goto :MENU

:ACT_6
call :DO_MOUSEFIX
pause
goto :MENU

:ACT_7
call :DO_GEN_RESTORE
pause
goto :MENU

:ACT_8
if not exist "%RESTOREBAT%" call :DO_GEN_RESTORE
call "%RESTOREBAT%"
goto :MENU

:ACT_9
call :NEW_STAMP
call :ENSURE_SUBS
call :DO_CS2CFG
pause
goto :MENU

:CMD_GEN_RESTORE
call :DO_GEN_RESTORE
goto :EOF

:CMD_FAST
call :NEW_STAMP
call :ENSURE_SUBS
call :DO_NETCODE
call :DO_MOUSE
call :DO_GAMEFEELING
call :DO_CS2CFG
call :DO_GEN_RESTORE
goto :EOF
