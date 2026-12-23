# ==============================================================================
# LEETED™ R14 PRO — 1-CLICK SWAP DEPLOYMENT SKRIPT (APPLY_R14_SWAP.ps1)
# ==============================================================================
# Tauscht nach Freigabe durch 777 das komplette Staged-Update aus
# C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\ in die Live-Umgebungen:
#   1. Live CS2 cfg (cfg/valve.rc, cfg/leeted/*.cfg ohne LEETED_, cfg/user/*.cfg, autoexec.cfg entfernt)
#   2. Projekt-Mirror C:\DEVKiTZ\01_PROJECTS\LEETED_R12_PRO_CFG
#   3. Steam localconfig.vdf (+exec valve.rc statt +exec autoexec.cfg)
#   4. LEETED Setup v1.33.7.77 (Source + Desktop Build + Repo Mirror + Startup Scripts)
# ==============================================================================
$ErrorActionPreference = "Stop"

$stageRoot = "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING"
$liveCfg   = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
$mirrorCfg = "C:\DEVKiTZ\01_PROJECTS\LEETED_R12_PRO_CFG"
$appSrc    = "C:\DEVKiTZ\01_PROJECTS\leeted-setup-v1.33.7.77"
$appRepo   = "C:\DEVKiTZ\01_PROJECTS\leeted-setup-v1.33.7.77-repo\src\v1.33.7.77"
$appDesk   = "C:\Users\BAZE²\Desktop\LEETED_Setup_v1.33.7.77\resources\app"
$startupDir= "C:\DEVKiTZ\04_SYSTEM\startup"

# 1. Backup Live CS2 CFG
$bakDir = "C:\DEVKiTZ\99_ARCHIVE\cs2_cfg_backup_before_R14_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
New-Item -ItemType Directory -Path $bakDir -Force | Out-Null
if (Test-Path "$liveCfg\autoexec.cfg") { Copy-Item "$liveCfg\autoexec.cfg" "$bakDir\" -Force }
Copy-Item "$liveCfg\leeted" "$bakDir\leeted" -Recurse -Force
Copy-Item "$liveCfg\user" "$bakDir\user" -Recurse -Force
Write-Host "[1/5] Backup des alten Stands gesichert nach: $bakDir" -ForegroundColor Cyan

# 2. Live CS2 CFG aktualisieren (valve.rc + autoexec.cfg Brücke rein, leeted/ ohne LEETED_ Präfix)
Copy-Item "$stageRoot\cfg\valve.rc" "$liveCfg\valve.rc" -Force
if (Test-Path "$stageRoot\cfg\autoexec.cfg") { Copy-Item "$stageRoot\cfg\autoexec.cfg" "$liveCfg\autoexec.cfg" -Force }
Get-ChildItem "$liveCfg\leeted" -File -Filter "*.cfg" | Remove-Item -Force
Copy-Item "$stageRoot\cfg\leeted\*.cfg" "$liveCfg\leeted\" -Force
if (Test-Path "$stageRoot\cfg\leeted\core") {
    New-Item -ItemType Directory -Path "$liveCfg\leeted\core" -Force | Out-Null
    Get-ChildItem "$liveCfg\leeted\core" -File -Filter "*.cfg" | Remove-Item -Force
    Copy-Item "$stageRoot\cfg\leeted\core\*.cfg" "$liveCfg\leeted\core\" -Force
}
Copy-Item "$stageRoot\cfg\user\*.cfg" "$liveCfg\user\" -Force
New-Item -ItemType Directory -Path "$liveCfg\user\moddleview" -Force | Out-Null
Copy-Item "$stageRoot\cfg\user\moddleview\*.cfg" "$liveCfg\user\moddleview\" -Force
Write-Host "[2/5] Live CS2 CFG aktualisiert (valve.rc + autoexec.cfg Brücke aktiv, leeted/*.cfg + core/*.cfg ohne LEETED_ Präfix)" -ForegroundColor Green

# 3. Projekt-Mirror C:\DEVKiTZ\01_PROJECTS\LEETED_R12_PRO_CFG synchronisieren
if (Test-Path $mirrorCfg) {
    Copy-Item "$stageRoot\cfg\valve.rc" "$mirrorCfg\valve.rc" -Force
    if (Test-Path "$stageRoot\cfg\autoexec.cfg") { Copy-Item "$stageRoot\cfg\autoexec.cfg" "$mirrorCfg\autoexec.cfg" -Force }
    if (Test-Path "$mirrorCfg\leeted") {
        Get-ChildItem "$mirrorCfg\leeted" -File -Filter "*.cfg" | Remove-Item -Force
        Copy-Item "$stageRoot\cfg\leeted\*.cfg" "$mirrorCfg\leeted\" -Force
        if (Test-Path "$stageRoot\cfg\leeted\core") {
            New-Item -ItemType Directory -Path "$mirrorCfg\leeted\core" -Force | Out-Null
            Get-ChildItem "$mirrorCfg\leeted\core" -File -Filter "*.cfg" | Remove-Item -Force
            Copy-Item "$stageRoot\cfg\leeted\core\*.cfg" "$mirrorCfg\leeted\core\" -Force
        }
    }
    if (Test-Path "$mirrorCfg\user") {
        Copy-Item "$stageRoot\cfg\user\*.cfg" "$mirrorCfg\user\" -Force
        New-Item -ItemType Directory -Path "$mirrorCfg\user\moddleview" -Force | Out-Null
        Copy-Item "$stageRoot\cfg\user\moddleview\*.cfg" "$mirrorCfg\user\moddleview\" -Force
    }
}
Write-Host "[3/5] Projekt-Mirror LEETED_R12_PRO_CFG synchronisiert" -ForegroundColor Green

# 4. Steam localconfig.vdf LaunchOptions (Standard 999 Hz: -high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc; 143 Hz optional via TargetFreq)
$leetedReg = "HKCU:\Software\LEETED\Netcode"
if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }
$regSnap = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
$targetFq = if ($regSnap -and $regSnap.TargetFreq -in @(999,143)) { [int]$regSnap.TargetFreq } else { 999 }
$defaultLo = "-high -threads 12 -novid -freq $targetFq +fps_max 999 +exec valve.rc"
$vdfPath = "C:\Program Files (x86)\Steam\userdata\52645\config\localconfig.vdf"
if (Test-Path $vdfPath) {
    $vdf = Get-Content $vdfPath -Raw -Encoding UTF8
    $vdf = [regex]::Replace($vdf, '("730"\s*\{[^}]*?"LaunchOptions"\s+")[^"]*(")', "`${1}$defaultLo`${2}", [System.Text.RegularExpressions.RegexOptions]::Singleline)
    [System.IO.File]::WriteAllText($vdfPath, $vdf, (New-Object System.Text.UTF8Encoding($false)))
}
Set-ItemProperty -Path $leetedReg -Name "TargetFreq" -Value $targetFq -Type DWord -Force
Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value $defaultLo -Force
if (-not $regSnap.LockedVideoPreset -or $regSnap.LockedVideoPreset -eq "STD") {
    Set-ItemProperty -Path $leetedReg -Name "LockedVideoPreset" -Value "ULTIMATE" -Force
}
Write-Host "[4/5] Steam LaunchOptions auf '$defaultLo' (${targetFq}Hz Standard) umgestellt" -ForegroundColor Green

# 5. LEETED Setup App & Startup Scripts aktualisieren (+ alte app.asar entfernen, damit Electron 100% die neue resources\app lädt!)
$oldAsar = "C:\Users\BAZE²\Desktop\LEETED_Setup_v1.33.7.77\resources\app.asar"
if (Test-Path $oldAsar) {
    Move-Item -Path $oldAsar -Destination "$bakDir\app.asar.bak_before_R14" -Force
    Write-Host "[OK] Alte app.asar aus resources\ ins Archiv verschoben (neue resources\app ist jetzt 100% aktiv!)" -ForegroundColor Yellow
}
$outerEngine = "C:\Users\BAZE²\Desktop\LEETED_Setup_v1.33.7.77\resources\scripts\LEETED_Engine.ps1"
if (Test-Path (Split-Path $outerEngine -Parent)) {
    Copy-Item "$stageRoot\app\scripts\LEETED_Engine.ps1" $outerEngine -Force
}
# Doppelten Nicht-Admin-Run-Key entfernen, damit beim Windows-Start nur 1x der Admin-Task DEVKiTZ_LEETED_v1_33_7_77_Admin_Boot startet!
Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "LEETED_v1_33_7_77" -Force -ErrorAction SilentlyContinue

foreach ($targetApp in @($appSrc, $appRepo, $appDesk)) {
    if (Test-Path $targetApp) {
        Copy-Item "$stageRoot\app\main.js" "$targetApp\main.js" -Force
        Copy-Item "$stageRoot\app\scripts\LEETED_Engine.ps1" "$targetApp\scripts\LEETED_Engine.ps1" -Force
        if (Test-Path "$stageRoot\app\scripts\leeterm-server.js") {
            Copy-Item "$stageRoot\app\scripts\leeterm-server.js" "$targetApp\scripts\leeterm-server.js" -Force
        }
        Copy-Item "$stageRoot\app\renderer\index.html" "$targetApp\renderer\index.html" -Force
        Copy-Item "$stageRoot\app\renderer\tray.html" "$targetApp\renderer\tray.html" -Force
        if (Test-Path "$stageRoot\app\renderer\gamemode.html") {
            Copy-Item "$stageRoot\app\renderer\gamemode.html" "$targetApp\renderer\gamemode.html" -Force
        }
        if (Test-Path "$stageRoot\app\renderer\dkz-leeterm-drawer.js") {
            Copy-Item "$stageRoot\app\renderer\dkz-leeterm-drawer.js" "$targetApp\renderer\dkz-leeterm-drawer.js" -Force
        }
    }
}
if (Test-Path $startupDir) {
    Copy-Item "$stageRoot\startup\dkz-cs2-clean-start.ps1" "$startupDir\dkz-cs2-clean-start.ps1" -Force
    Copy-Item "$stageRoot\startup\dkz-cs2-pro-restore.ps1" "$startupDir\dkz-cs2-pro-restore.ps1" -Force
    & "$startupDir\dkz-cs2-pro-restore.ps1" -Silent
}
Write-Host "[5/5] LEETED Setup v1.33.7.77 (inkl. Popup-Infos) & Startup-Skripte aktualisiert!" -ForegroundColor Green
Write-Host "==============================================================================" -ForegroundColor Green
Write-Host "  LEETED R14 PRO SWAP 100% ABGESCHLOSSEN!                                     " -ForegroundColor Green
Write-Host "==============================================================================" -ForegroundColor Green
