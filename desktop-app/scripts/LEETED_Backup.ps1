# ==============================================================================
#  LΞΞ7ΞÐ™ GAME-FEELING BACKUP & RESTORE ENGINE (v1.33.7.008)
#  - Non-interactive CLI & API helper for Documents\LEETED_BACKUPS
#  - Modes: list, backup_fast, backup_area, mousefix, gen_restore, open_dir
# ==============================================================================
param(
  [string]$Mode = 'list',
  [string]$FixName = 'LEETED_1to1',
  [string]$Areas = 'Netcode,Mouse,GameFeeling,CS2_CFG'
)

$ErrorActionPreference = 'SilentlyContinue'

$BaseDir    = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'LEETED_BACKUPS'
$SnapRoot   = Join-Path $BaseDir 'Snapshots'
$LatestRoot = Join-Path $BaseDir 'LATEST'
$RestoreDir = Join-Path $BaseDir 'RESTORE'
$RestoreBat = Join-Path $RestoreDir 'RESTORE_ALL.bat'

$Cs2LiveCfg    = 'C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg'
$Steam730Cfg   = 'C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg'
$SetupProfiles = 'C:\DEVKiTZ\04_SYSTEM\LEETED_USER_VAULTS\SETUP_PROFILES.json'

function Ensure-VaultStructure {
  foreach ($d in @($BaseDir, $SnapRoot, $LatestRoot, $RestoreDir)) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
  }
  foreach ($sub in @('Registry', 'Mouse', 'Netcode', 'GameFeeling', 'CS2_CFG')) {
    $ld = Join-Path $LatestRoot $sub
    if (-not (Test-Path $ld)) { New-Item -ItemType Directory -Path $ld -Force | Out-Null }
  }
}

function Write-TextUtf8NoBomCrlf([string]$Path, [string]$Text) {
  $crlf = $Text -replace "`r?`n", "`r`n"
  [System.IO.File]::WriteAllText($Path, $crlf, (New-Object System.Text.UTF8Encoding($false)))
}

function Export-RegSafe([string]$KeyPath, [string]$DestFile, [System.Collections.Generic.List[string]]$Warnings) {
  try {
    $out = & reg.exe export $KeyPath $DestFile /y 2>&1
    if ($LASTEXITCODE -ne 0) {
      $Warnings.Add("RegExport skipped/partial ($KeyPath): exit=$LASTEXITCODE")
      return $false
    }
    return (Test-Path $DestFile)
  } catch {
    $Warnings.Add("RegExport error ($KeyPath): $($_.Exception.Message)")
    return $false
  }
}

function Mirror-AreaToLatest([string]$AreaSrc, [string]$AreaName) {
  $dest = Join-Path $LatestRoot $AreaName
  if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Path $dest -Force | Out-Null }
  if (Test-Path $AreaSrc) {
    Copy-Item -Path (Join-Path $AreaSrc '*') -Destination $dest -Recurse -Force -ErrorAction SilentlyContinue
  }
}

function Export-NetcodeArea([string]$SnapDir, [System.Collections.Generic.List[string]]$Warnings) {
  $dir = Join-Path $SnapDir 'Netcode'
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' (Join-Path $dir 'Tcpip_Parameters.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters' (Join-Path $dir 'Tcpip6_Parameters.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters' (Join-Path $dir 'AFD_Parameters.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' (Join-Path $dir 'Multimedia_SystemProfile.reg') $Warnings

  $istLines = New-Object System.Collections.Generic.List[string]
  $istLines.Add("============================================================================")
  $istLines.Add("LEETED NETCODE IST-WERTE - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
  $istLines.Add("============================================================================")
  foreach ($cmd in @(
    @{ Title = 'netsh int tcp show global'; Args = @('int','tcp','show','global') },
    @{ Title = 'netsh int tcp show supplemental'; Args = @('int','tcp','show','supplemental') },
    @{ Title = 'netsh int ip show global'; Args = @('int','ip','show','global') },
    @{ Title = 'netsh int ipv4 show subinterfaces'; Args = @('int','ipv4','show','subinterfaces') }
  )) {
    $istLines.Add("")
    $istLines.Add("--- $($cmd.Title) ---")
    try {
      $res = & netsh.exe @($cmd.Args) 2>&1 | Out-String
      $istLines.Add($res.TrimEnd())
    } catch {
      $istLines.Add("ERROR: $($_.Exception.Message)")
    }
  }
  Write-TextUtf8NoBomCrlf (Join-Path $dir 'IST-Werte.txt') ($istLines -join "`r`n")
  Mirror-AreaToLatest $dir 'Netcode'
}

function Export-MouseArea([string]$SnapDir, [System.Collections.Generic.List[string]]$Warnings) {
  $dir = Join-Path $SnapDir 'Mouse'
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $null = Export-RegSafe 'HKCU\Control Panel\Mouse' (Join-Path $dir 'HKCU_Mouse.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters' (Join-Path $dir 'HKLM_mouclass_Parameters.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters' (Join-Path $dir 'HKLM_mouhid_Parameters.reg') $Warnings
  $null = Export-RegSafe 'HKCU\Control Panel\Desktop' (Join-Path $dir 'HKCU_Desktop.reg') $Warnings
  Mirror-AreaToLatest $dir 'Mouse'
}

function Export-GameFeelingArea([string]$SnapDir, [System.Collections.Generic.List[string]]$Warnings) {
  $dir = Join-Path $SnapDir 'GameFeeling'
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl' (Join-Path $dir 'PriorityControl.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' (Join-Path $dir 'Memory_Management.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel' (Join-Path $dir 'SessionManager_kernel.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' (Join-Path $dir 'MMCSS.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' (Join-Path $dir 'MMCSS_Tasks_Games.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' (Join-Path $dir 'GraphicsDrivers.reg') $Warnings
  $null = Export-RegSafe 'HKCU\System\GameConfigStore' (Join-Path $dir 'HKCU_GameConfigStore.reg') $Warnings
  $null = Export-RegSafe 'HKCU\Software\Microsoft\GameBar' (Join-Path $dir 'HKCU_GameBar.reg') $Warnings
  try {
    $pwr = & powercfg.exe /getactivescheme 2>&1 | Out-String
    Write-TextUtf8NoBomCrlf (Join-Path $dir 'powercfg_activescheme.txt') $pwr.Trim()
  } catch {
    $Warnings.Add("powercfg export error: $($_.Exception.Message)")
  }
  Mirror-AreaToLatest $dir 'GameFeeling'
}

function Export-Cs2CfgArea([string]$SnapDir, [System.Collections.Generic.List[string]]$Warnings) {
  $dir = Join-Path $SnapDir 'CS2_CFG'
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  if (Test-Path $Cs2LiveCfg) {
    $dstLive = Join-Path $dir 'csgo_cfg'
    New-Item -ItemType Directory -Path $dstLive -Force | Out-Null
    Copy-Item -Path (Join-Path $Cs2LiveCfg '*') -Destination $dstLive -Recurse -Force -ErrorAction SilentlyContinue
  } else {
    $Warnings.Add("CS2 Live CFG path missing: $Cs2LiveCfg")
  }
  if (Test-Path $Steam730Cfg) {
    $dst730 = Join-Path $dir 'steam_730_local_cfg'
    New-Item -ItemType Directory -Path $dst730 -Force | Out-Null
    Copy-Item -Path (Join-Path $Steam730Cfg '*') -Destination $dst730 -Recurse -Force -ErrorAction SilentlyContinue
  } else {
    $Warnings.Add("Steam 730 local cfg path missing: $Steam730Cfg")
  }
  if (Test-Path $SetupProfiles) {
    Copy-Item -Path $SetupProfiles -Destination (Join-Path $dir 'SETUP_PROFILES.json') -Force -ErrorAction SilentlyContinue
  }
  if (Test-Path 'HKCU:\Software\LEETED') {
    $null = Export-RegSafe 'HKCU\Software\LEETED' (Join-Path $dir 'HKCU_LEETED.reg') $Warnings
  }
  Mirror-AreaToLatest $dir 'CS2_CFG'
}

function Export-RegistryArea([string]$SnapDir, [System.Collections.Generic.List[string]]$Warnings) {
  $dir = Join-Path $SnapDir 'Registry'
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $null = Export-RegSafe 'HKLM\SYSTEM' (Join-Path $dir 'HKLM_SYSTEM.reg') $Warnings
  $null = Export-RegSafe 'HKLM\SOFTWARE' (Join-Path $dir 'HKLM_SOFTWARE.reg') $Warnings
  $null = Export-RegSafe 'HKLM\HARDWARE' (Join-Path $dir 'HKLM_HARDWARE.reg') $Warnings
  $null = Export-RegSafe 'HKCU' (Join-Path $dir 'HKCU.reg') $Warnings
  $null = Export-RegSafe 'HKU\.DEFAULT' (Join-Path $dir 'HKU_DEFAULT.reg') $Warnings
  Mirror-AreaToLatest $dir 'Registry'
}

function New-RestoreAllBat {
  Ensure-VaultStructure
  $content = @'
@echo off
chcp 65001 >nul
setlocal EnableExtensions
title LEETED(TM) RESTORE_ALL - Game-Feeling Recovery

set "ROOT=%USERPROFILE%\Documents\LEETED_BACKUPS"
set "LATEST=%ROOT%\LATEST"
set "CS2_LIVE_CFG=C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
set "STEAM_730_CFG=C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg"
set "SETUP_PROFILES=C:\DEVKiTZ\04_SYSTEM\LEETED_USER_VAULTS\SETUP_PROFILES.json"

:R_MENU
cls
echo ============================================================================
echo   LΞΞ7ΞÐ™ RESTORE_ALL - WIEDERHERSTELLUNG AUS LATEST
echo ============================================================================
echo   Quelle: "%LATEST%"
echo ============================================================================
echo   [1] Selektiv: Netcode / TCP-IP wiederherstellen (Admin empfohlen)
echo   [2] Selektiv: Mouse-Einstellungen wiederherstellen
echo   [3] Selektiv: Game-Feeling (MMCSS/Priority/GameBar) wiederherstellen
echo   [4] Selektiv: CS2 CFG, Steam 730 CFG, SETUP_PROFILES ^& HKCU\Software\LEETED
echo   [5] Selektiv: ALLES oben (1 + 2 + 3 + 4, ohne Full-Hive)
echo   [6] VOLL-HIVE RESTORE (HKLM\SYSTEM, SOFTWARE, HKCU, HKU\.DEFAULT) [VORSICHT!]
echo   [0] Abbrechen
echo.
set "RC="
set /p "RC=Restore-Auswahl [0-6]: "
if "%RC%"=="1" goto :R_NETCODE
if "%RC%"=="2" goto :R_MOUSE
if "%RC%"=="3" goto :R_GAMEFEELING
if "%RC%"=="4" goto :R_CS2CFG
if "%RC%"=="5" goto :R_SELECTIVE_ALL
if "%RC%"=="6" goto :R_FULL_HIVE
if "%RC%"=="0" goto :EOF
goto :R_MENU

:R_NETCODE
echo [*] Importiere Netcode Registry-Backups...
if exist "%LATEST%\Netcode\Tcpip_Parameters.reg" reg import "%LATEST%\Netcode\Tcpip_Parameters.reg"
if exist "%LATEST%\Netcode\Tcpip6_Parameters.reg" reg import "%LATEST%\Netcode\Tcpip6_Parameters.reg"
if exist "%LATEST%\Netcode\AFD_Parameters.reg" reg import "%LATEST%\Netcode\AFD_Parameters.reg"
if exist "%LATEST%\Netcode\Multimedia_SystemProfile.reg" reg import "%LATEST%\Netcode\Multimedia_SystemProfile.reg"
echo [OK] Netcode-Restore abgeschlossen.
if "%RC%"=="5" goto :R_MOUSE
pause
goto :R_MENU

:R_MOUSE
echo [*] Importiere Mouse Registry-Backups...
if exist "%LATEST%\Mouse\HKCU_Mouse.reg" reg import "%LATEST%\Mouse\HKCU_Mouse.reg"
if exist "%LATEST%\Mouse\HKLM_mouclass_Parameters.reg" reg import "%LATEST%\Mouse\HKLM_mouclass_Parameters.reg"
if exist "%LATEST%\Mouse\HKLM_mouhid_Parameters.reg" reg import "%LATEST%\Mouse\HKLM_mouhid_Parameters.reg"
if exist "%LATEST%\Mouse\HKCU_Desktop.reg" reg import "%LATEST%\Mouse\HKCU_Desktop.reg"
rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True
echo [OK] Mouse-Restore abgeschlossen.
if "%RC%"=="5" goto :R_GAMEFEELING
pause
goto :R_MENU

:R_GAMEFEELING
echo [*] Importiere Game-Feeling Registry-Backups...
if exist "%LATEST%\GameFeeling\PriorityControl.reg" reg import "%LATEST%\GameFeeling\PriorityControl.reg"
if exist "%LATEST%\GameFeeling\Memory_Management.reg" reg import "%LATEST%\GameFeeling\Memory_Management.reg"
if exist "%LATEST%\GameFeeling\SessionManager_kernel.reg" reg import "%LATEST%\GameFeeling\SessionManager_kernel.reg"
if exist "%LATEST%\GameFeeling\MMCSS.reg" reg import "%LATEST%\GameFeeling\MMCSS.reg"
if exist "%LATEST%\GameFeeling\MMCSS_Tasks_Games.reg" reg import "%LATEST%\GameFeeling\MMCSS_Tasks_Games.reg"
if exist "%LATEST%\GameFeeling\GraphicsDrivers.reg" reg import "%LATEST%\GameFeeling\GraphicsDrivers.reg"
if exist "%LATEST%\GameFeeling\HKCU_GameConfigStore.reg" reg import "%LATEST%\GameFeeling\HKCU_GameConfigStore.reg"
if exist "%LATEST%\GameFeeling\HKCU_GameBar.reg" reg import "%LATEST%\GameFeeling\HKCU_GameBar.reg"
echo [OK] Game-Feeling-Restore abgeschlossen.
if "%RC%"=="5" goto :R_CS2CFG
pause
goto :R_MENU

:R_CS2CFG
echo [*] Stelle CS2 CFG, Steam 730 CFG, SETUP_PROFILES.json ^& HKCU\Software\LEETED wieder her...
if exist "%LATEST%\CS2_CFG\csgo_cfg" xcopy "%LATEST%\CS2_CFG\csgo_cfg\*" "%CS2_LIVE_CFG%\" /E /I /Y /Q
if exist "%LATEST%\CS2_CFG\steam_730_local_cfg" xcopy "%LATEST%\CS2_CFG\steam_730_local_cfg\*" "%STEAM_730_CFG%\" /E /I /Y /Q
if exist "%LATEST%\CS2_CFG\SETUP_PROFILES.json" copy /Y "%LATEST%\CS2_CFG\SETUP_PROFILES.json" "%SETUP_PROFILES%"
if exist "%LATEST%\CS2_CFG\HKCU_LEETED.reg" reg import "%LATEST%\CS2_CFG\HKCU_LEETED.reg"
echo [OK] CS2_CFG-Restore abgeschlossen.
pause
goto :R_MENU

:R_SELECTIVE_ALL
goto :R_NETCODE

:R_FULL_HIVE
echo.
echo [WARNUNG] VOLL-HIVE RESTORE ueberschreibt SYSTEM, SOFTWARE, HKCU und HKU\.DEFAULT!
set "C1="
set /p "C1=Bestaetigung 1/2 - Fortfahren? [J/N]: "
if /i not "%C1%"=="J" goto :R_MENU
set "C2="
set /p "C2=Bestaetigung 2/2 - Tippe exakt RESTORE zum Ausfuehren: "
if not "%C2%"=="RESTORE" goto :R_MENU
echo [*] Importiere Full-Hive Backups...
if exist "%LATEST%\Registry\HKCU.reg" reg import "%LATEST%\Registry\HKCU.reg"
if exist "%LATEST%\Registry\HKU_DEFAULT.reg" reg import "%LATEST%\Registry\HKU_DEFAULT.reg"
if exist "%LATEST%\Registry\HKLM_SYSTEM.reg" reg import "%LATEST%\Registry\HKLM_SYSTEM.reg"
if exist "%LATEST%\Registry\HKLM_SOFTWARE.reg" reg import "%LATEST%\Registry\HKLM_SOFTWARE.reg"
echo [OK] Voll-Hive Restore beendet. Neustart empfohlen.
pause
goto :R_MENU
'@
  Write-TextUtf8NoBomCrlf $RestoreBat $content
}

function New-MouseFixPackage([string]$RawName) {
  Ensure-VaultStructure
  $fn = ($RawName -replace '[^A-Za-z0-9_\-]', '_')
  if (-not $fn) { $fn = 'LEETED_1to1' }
  $dir = Join-Path $BaseDir ("MouseFix_$fn")
  New-Item -ItemType Directory -Path $dir -Force | Out-Null

  $m = Get-ItemProperty 'HKCU:\Control Panel\Mouse' -ErrorAction Stop
  $xBytes = [byte[]]$m.SmoothMouseXCurve
  $yBytes = [byte[]]$m.SmoothMouseYCurve
  $xHex = ([BitConverter]::ToString($xBytes) -replace '-', ',').ToLower()
  $yHex = ([BitConverter]::ToString($yBytes) -replace '-', ',').ToLower()

  $werteLines = @(
    "LEETED MOUSEFIX WERTE: $fn",
    "Erstellt: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
    "MouseSensitivity  = $($m.MouseSensitivity)",
    "MouseSpeed        = $($m.MouseSpeed)",
    "MouseThreshold1   = $($m.MouseThreshold1)",
    "MouseThreshold2   = $($m.MouseThreshold2)",
    "SmoothMouseXCurve = $xHex",
    "SmoothMouseYCurve = $yHex"
  )
  Write-TextUtf8NoBomCrlf (Join-Path $dir 'Werte.txt') ($werteLines -join "`r`n")

  $regLines = @(
    'Windows Registry Editor Version 5.00',
    '',
    '[HKEY_CURRENT_USER\Control Panel\Mouse]',
    "`"MouseSensitivity`"=`"$($m.MouseSensitivity)`"",
    "`"MouseSpeed`"=`"$($m.MouseSpeed)`"",
    "`"MouseThreshold1`"=`"$($m.MouseThreshold1)`"",
    "`"MouseThreshold2`"=`"$($m.MouseThreshold2)`"",
    "`"SmoothMouseXCurve`"=hex:$xHex",
    "`"SmoothMouseYCurve`"=hex:$yHex",
    '',
    '[HKEY_USERS\.DEFAULT\Control Panel\Mouse]',
    "`"MouseSensitivity`"=`"$($m.MouseSensitivity)`"",
    "`"MouseSpeed`"=`"$($m.MouseSpeed)`"",
    "`"MouseThreshold1`"=`"$($m.MouseThreshold1)`"",
    "`"MouseThreshold2`"=`"$($m.MouseThreshold2)`"",
    "`"SmoothMouseXCurve`"=hex:$xHex",
    "`"SmoothMouseYCurve`"=hex:$yHex",
    ''
  )
  $regContent = ($regLines -join "`r`n")
  [System.IO.File]::WriteAllText((Join-Path $dir "$fn.reg"), $regContent, (New-Object System.Text.UnicodeEncoding($false, $true)))

  $batLines = @(
    '@echo off',
    'chcp 65001 >nul',
    "echo [*] Wende MouseFix $fn an...",
    "reg import `"%~dp0$fn.reg`"",
    'rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True',
    "echo [OK] MouseFix $fn angewendet.",
    'pause'
  )
  Write-TextUtf8NoBomCrlf (Join-Path $dir "Apply_$fn.bat") ($batLines -join "`r`n")
  return $dir
}


function New-NetcodeFixPackage([string]$RawName) {
  $safe = ($RawName -replace '[^A-Za-z0-9_\-]', '_')
  if (-not $safe) { $safe = 'LEETED_Net_Custom' }
  $fixDir = Join-Path $BaseDir ("NetcodeFix_" + $safe)
  New-Item -ItemType Directory -Path $fixDir -Force | Out-Null

  $leetedReg = Get-ItemProperty 'HKCU:\Software\LEETED\Netcode' -ErrorAction SilentlyContinue
  $mmcss = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' -ErrorAction SilentlyContinue
  $afd   = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters' -ErrorAction SilentlyContinue
  $tcp   = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -ErrorAction SilentlyContinue

  $mtu   = if ($leetedReg -and $leetedReg.TargetMtu) { [int]$leetedReg.TargetMtu } else { 1420 }
  $ttl   = if ($leetedReg -and $leetedReg.CustomTTL) { [int]$leetedReg.CustomTTL } else { 58 }
  $rate  = if ($leetedReg -and $leetedReg.RateValue) { [int]$leetedReg.RateValue } else { 393216 }
  $tick  = if ($leetedReg -and $null -ne $leetedReg.Cs2ExtraTick) { [int]$leetedReg.Cs2ExtraTick } else { 1 }
  $rcv   = if ($afd -and $afd.DefaultReceiveWindow) { [int]$afd.DefaultReceiveWindow } else { 131072 }
  $snd   = if ($afd -and $afd.DefaultSendWindow) { [int]$afd.DefaultSendWindow } else { 131072 }
  $throt = if ($mmcss -and $null -ne $mmcss.NetworkThrottlingIndex) { [uint32]$mmcss.NetworkThrottlingIndex } else { 10 }
  $defTtl = if ($tcp -and $tcp.DefaultTTL) { [int]$tcp.DefaultTTL } else { $ttl }

  $werte = @(
    "=== NETCODEFIX `"$safe`" ===",
    "Erstellt: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
    "TargetMtu = $mtu",
    "DefaultTTL = $defTtl",
    "AFD_ReceiveWindow = $rcv",
    "AFD_SendWindow = $snd",
    "NetworkThrottlingIndex = $throt",
    "CS2_Rate = $rate",
    "CS2_ExtraTick = $tick"
  ) -join "`r`n"
  Write-TextUtf8NoBomCrlf (Join-Path $fixDir 'Werte.txt') $werte

  $bat = @(
    "@echo off",
    "title NetcodeFix `"$safe`" - LEETED",
    "net session >nul 2>&1",
    "if %errorLevel% neq 0 ( echo Bitte als Administrator ausfuehren! & pause & exit /b 1 )",
    "echo [*] Wende NetcodeFix `"$safe`" an (MTU=$mtu TTL=$defTtl AFD=$rcv/$snd Throt=$throt Rate=$rate Tick=$tick)...",
    "reg add `"HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters`" /v DefaultReceiveWindow /t REG_DWORD /d $rcv /f",
    "reg add `"HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters`" /v DefaultSendWindow /t REG_DWORD /d $snd /f",
    "reg add `"HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters`" /v FastSendDatagramThreshold /t REG_DWORD /d $mtu /f",
    "reg add `"HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters`" /v DefaultTTL /t REG_DWORD /d $defTtl /f",
    "reg add `"HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile`" /v NetworkThrottlingIndex /t REG_DWORD /d $throt /f",
    "reg add `"HKCU\Software\LEETED\Netcode`" /v TargetMtu /t REG_DWORD /d $mtu /f",
    "reg add `"HKCU\Software\LEETED\Netcode`" /v CustomTTL /t REG_DWORD /d $defTtl /f",
    "reg add `"HKCU\Software\LEETED\Netcode`" /v RateValue /t REG_DWORD /d $rate /f",
    "reg add `"HKCU\Software\LEETED\Netcode`" /v Cs2ExtraTick /t REG_DWORD /d $tick /f",
    "ipconfig /flushdns >nul 2>&1",
    "echo [OK] NetcodeFix `"$safe`" angewendet!",
    "pause"
  ) -join "`r`n"
  Write-TextUtf8NoBomCrlf (Join-Path $fixDir ("Apply_" + $safe + ".bat")) $bat
  return $safe
}

function Get-VaultSummary([string]$ModeUsed, [string[]]$AreasDone, [System.Collections.Generic.List[string]]$Warnings, [string]$FixCreated) {
  Ensure-VaultStructure
  $snaps = @(Get-ChildItem -Path $SnapRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending)
  $latestSnap = if ($snaps.Count -gt 0) { $snaps[0].Name } else { '' }
  $lastTime = if ($snaps.Count -gt 0) { $snaps[0].LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss') } else { '' }
  $bytes = 0L
  try {
    $sum = Get-ChildItem -Path $BaseDir -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
    if ($sum -and $sum.Sum) { $bytes = [int64]$sum.Sum }
  } catch {}
  $sizeMb = [math]::Round($bytes / 1MB, 2)
  $fixes = @(Get-ChildItem -Path $BaseDir -Directory -Filter 'MouseFix_*' -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object { $_.Name -replace '^MouseFix_', '' })
  $netFixes = @(Get-ChildItem -Path $BaseDir -Directory -Filter 'NetcodeFix_*' -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object { $_.Name -replace '^NetcodeFix_', '' })

  $out = [ordered]@{
    type             = 'backup_result'
    ok               = $true
    mode             = $ModeUsed
    baseDir          = $BaseDir
    latestSnapshot   = $latestSnap
    snapshotCount    = $snaps.Count
    totalSizeMb      = $sizeMb
    mouseFixes       = $fixes
    netcodeFixes     = $netFixes
    restoreBatExists = (Test-Path $RestoreBat)
    lastBackupTime   = $lastTime
  }
  if ($AreasDone -and $AreasDone.Count -gt 0) { $out.areasExported = $AreasDone }
  if ($FixCreated) { $out.fixCreated = $FixCreated }
  if ($Warnings -and $Warnings.Count -gt 0) { $out.warnings = $Warnings.ToArray() }
  return ($out | ConvertTo-Json -Compress -Depth 5)
}

Ensure-VaultStructure
$warnings = New-Object System.Collections.Generic.List[string]
$areasDone = @()
$fixCreated = ''
$modeKey = $Mode.ToLowerInvariant()

switch ($modeKey) {
  'list' {
    Write-Output (Get-VaultSummary -ModeUsed 'list' -AreasDone @() -Warnings $warnings -FixCreated '')
    exit 0
  }
  'backup_fast' {
    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $snapDir = Join-Path $SnapRoot $stamp
    New-Item -ItemType Directory -Path $snapDir -Force | Out-Null
    Export-NetcodeArea $snapDir $warnings
    Export-MouseArea $snapDir $warnings
    Export-GameFeelingArea $snapDir $warnings
    Export-Cs2CfgArea $snapDir $warnings
    New-RestoreAllBat
    $areasDone = @('Netcode', 'Mouse', 'GameFeeling', 'CS2_CFG')
    Write-Output (Get-VaultSummary -ModeUsed 'backup_fast' -AreasDone $areasDone -Warnings $warnings -FixCreated '')
    exit 0
  }
  'backup_area' {
    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $snapDir = Join-Path $SnapRoot $stamp
    New-Item -ItemType Directory -Path $snapDir -Force | Out-Null
    $req = @($Areas -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $doneList = New-Object System.Collections.Generic.List[string]
    foreach ($a in $req) {
      switch -Regex ($a.ToLowerInvariant()) {
        '^reg' { Export-RegistryArea $snapDir $warnings; $doneList.Add('Registry') }
        '^net' { Export-NetcodeArea $snapDir $warnings; $doneList.Add('Netcode') }
        '^mou' { Export-MouseArea $snapDir $warnings; $doneList.Add('Mouse') }
        '^game' { Export-GameFeelingArea $snapDir $warnings; $doneList.Add('GameFeeling') }
        '^cs2' { Export-Cs2CfgArea $snapDir $warnings; $doneList.Add('CS2_CFG') }
      }
    }
    New-RestoreAllBat
    $areasDone = $doneList.ToArray()
    Write-Output (Get-VaultSummary -ModeUsed 'backup_area' -AreasDone $areasDone -Warnings $warnings -FixCreated '')
    exit 0
  }
  'mousefix' {
    $fixCreated = New-MouseFixPackage -RawName $FixName
    Write-Output (Get-VaultSummary -ModeUsed 'mousefix' -AreasDone @() -Warnings $warnings -FixCreated $fixCreated)
    exit 0
  }
  'netcodefix' {
    $fixCreated = New-NetcodeFixPackage -RawName $FixName
    Write-Output (Get-VaultSummary -ModeUsed 'netcodefix' -AreasDone @() -Warnings $warnings -FixCreated $fixCreated)
    exit 0
  }
  'apply_mousefix' {
    $safe = ($FixName -replace '[^A-Za-z0-9_\-]', '_')
    $bat = Join-Path $BaseDir ("MouseFix_" + $safe + "\Apply_" + $safe + ".bat")
    if (Test-Path $bat) { Start-Process 'cmd.exe' -ArgumentList "/c `"`"$bat`"`"" -Verb RunAs } else { $warnings.Add("MouseFix nicht gefunden: $bat") }
    Write-Output (Get-VaultSummary -ModeUsed 'apply_mousefix' -AreasDone @() -Warnings $warnings -FixCreated $safe)
    exit 0
  }
  'apply_netcodefix' {
    $safe = ($FixName -replace '[^A-Za-z0-9_\-]', '_')
    $bat = Join-Path $BaseDir ("NetcodeFix_" + $safe + "\Apply_" + $safe + ".bat")
    if (Test-Path $bat) { Start-Process 'cmd.exe' -ArgumentList "/c `"`"$bat`"`"" -Verb RunAs } else { $warnings.Add("NetcodeFix nicht gefunden: $bat") }
    Write-Output (Get-VaultSummary -ModeUsed 'apply_netcodefix' -AreasDone @() -Warnings $warnings -FixCreated $safe)
    exit 0
  }
  'gen_restore' {
    New-RestoreAllBat
    Write-Output (Get-VaultSummary -ModeUsed 'gen_restore' -AreasDone @() -Warnings $warnings -FixCreated '')
    exit 0
  }
  'open_dir' {
    try { Start-Process 'explorer.exe' -ArgumentList $BaseDir } catch { $warnings.Add($_.Exception.Message) }
    Write-Output (Get-VaultSummary -ModeUsed 'open_dir' -AreasDone @() -Warnings $warnings -FixCreated '')
    exit 0
  }
  default {
    Write-Output (Get-VaultSummary -ModeUsed $modeKey -AreasDone @() -Warnings $warnings -FixCreated '')
    exit 0
  }
}
