# ==============================================================================
# LΞΞ7ΞÐ™ R14 PRO wxr.on1 — Idempotent Auto-Bootstrap & Self-Healing Engine
# - Works on fresh PC, fresh Windows, fresh CS2 reinstall & every app boot
# - Never overwrites existing user crosshairs/sens/options (cfg/user/* protected!)
# - Never writes to Desktop
# ==============================================================================
param(
    [switch]$Silent,
    [switch]$InstallToProgramFiles,
    [switch]$ApplySystemState
)

$ErrorActionPreference = "SilentlyContinue"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-BsLog([string]$msg, [string]$color = "Green") {
    if (-not $Silent) { Write-Host $msg -ForegroundColor $color }
}

function Copy-Utf8NoBomIfMissing([string]$src, [string]$dst, [switch]$Overwrite) {
    if (-not (Test-Path $src)) { return $false }
    if ((-not $Overwrite) -and (Test-Path $dst)) { return $false }
    $parent = Split-Path -Parent $dst
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    $ext = [System.IO.Path]::GetExtension($src).ToLowerInvariant()
    if ($ext -in @('.cfg', '.rc', '.txt', '.md', '.json')) {
        $raw = [System.IO.File]::ReadAllText($src, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
        if (Test-Path $dst) { try { (Get-Item $dst -Force).IsReadOnly = $false } catch {} }
        [System.IO.File]::WriteAllText($dst, $raw, $Utf8NoBom)
    } else {
        Copy-Item -Path $src -Destination $dst -Force
    }
    return $true
}

function Resolve-SteamAndCs2 {
    $steamRoot = $null
    try {
        $sp = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -Name "SteamPath" -ErrorAction SilentlyContinue).SteamPath
        if ($sp) {
            $norm = ($sp -replace '/', '\').TrimEnd('\')
            if (Test-Path $norm) { $steamRoot = $norm }
        }
    } catch {}
    if (-not $steamRoot) {
        $steamRoot = @("C:\Program Files (x86)\Steam", "C:\Program Files\Steam", "D:\Steam", "E:\Steam") | Where-Object { Test-Path $_ } | Select-Object -First 1
    }
    if (-not $steamRoot) { $steamRoot = "C:\Program Files (x86)\Steam" }

    $libs = New-Object System.Collections.Generic.List[string]
    $libs.Add($steamRoot)
    $libVdf = Join-Path $steamRoot "steamapps\libraryfolders.vdf"
    if (Test-Path $libVdf) {
        try {
            $rawLib = Get-Content $libVdf -Raw -Encoding UTF8
            foreach ($m in [regex]::Matches($rawLib, '"path"\s+"([^"]+)"')) {
                $lp = ($m.Groups[1].Value -replace '\\\\', '\').TrimEnd('\')
                if ($lp -and -not ($libs | Where-Object { $_ -ieq $lp })) { $libs.Add($lp) }
            }
        } catch {}
    }

    $cs2Root = $null
    foreach ($lib in $libs) {
        $cand = Join-Path $lib "steamapps\common\Counter-Strike Global Offensive"
        if ((Test-Path (Join-Path $cand "game\csgo\cfg")) -or (Test-Path (Join-Path $cand "game\bin\win64\cs2.exe"))) {
            $cs2Root = $cand; break
        }
    }
    if (-not $cs2Root) { $cs2Root = Join-Path $steamRoot "steamapps\common\Counter-Strike Global Offensive" }
    return @{
        SteamRoot  = $steamRoot
        SteamExe   = Join-Path $steamRoot "steam.exe"
        Cs2Root    = $cs2Root
        CsgoCfgDir = Join-Path $cs2Root "game\csgo\cfg"
    }
}

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$wxrRoot = "C:\Program Files\leeted\wxr.on1"
$envInfo = Resolve-SteamAndCs2
$interactiveUser = (Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue).UserName
if (-not $interactiveUser) { $interactiveUser = [Security.Principal.WindowsIdentity]::GetCurrent().Name }

# ------------------------------------------------------------------------------
# 1. Optional Install / Update to C:\Program Files\leeted\wxr.on1 (Fresh PC)
# ------------------------------------------------------------------------------
if ($InstallToProgramFiles) {
    $repoRoot = Split-Path -Parent $PSScriptRoot
    foreach ($sub in @("resources\app", "resources\app\cfg-seed", "scripts", "handbooks", "tools")) {
        New-Item -ItemType Directory -Path (Join-Path $wxrRoot $sub) -Force | Out-Null
    }
    if (Test-Path (Join-Path $repoRoot "desktop-app")) {
        Copy-Item -Path (Join-Path $repoRoot "desktop-app\*") -Destination (Join-Path $wxrRoot "resources\app") -Recurse -Force
    }
    if (Test-Path (Join-Path $repoRoot "cfg")) {
        Copy-Item -Path (Join-Path $repoRoot "cfg\*") -Destination (Join-Path $wxrRoot "resources\app\cfg-seed") -Recurse -Force
    }
    if (Test-Path (Join-Path $repoRoot "startup")) {
        Copy-Item -Path (Join-Path $repoRoot "startup\*") -Destination (Join-Path $wxrRoot "scripts") -Recurse -Force
        Copy-Item -Path (Join-Path $repoRoot "startup\*.ps1") -Destination (Join-Path $wxrRoot "resources\app\scripts") -Force
    }
    if (Test-Path (Join-Path $repoRoot "docs")) {
        Get-ChildItem (Join-Path $repoRoot "docs") -File | Where-Object { $_.Extension -in @('.pdf', '.html') } | ForEach-Object {
            Copy-Item $_.FullName (Join-Path $wxrRoot "handbooks\$($_.Name)") -Force
        }
    }
    if (Test-Path (Join-Path $repoRoot "INSTALL_LEETED_R14_PRO.bat")) {
        Copy-Item (Join-Path $repoRoot "INSTALL_LEETED_R14_PRO.bat") (Join-Path $wxrRoot "INSTALL_LEETED_R14_PRO.bat") -Force
    }
    $exeTarget = Join-Path $wxrRoot "LEETED_wxr.on1.exe"
    $cmdFallback = Join-Path $wxrRoot "LEETED_wxr.on1.cmd"
    if (-not (Test-Path $exeTarget) -and -not (Test-Path $cmdFallback)) {
        $cmdTxt = "@echo off`r`ncd /d `"%~dp0resources\app`"`r`nwhere electron >nul 2>&1 && (start `"`" electron . & exit /b 0)`r`nnpx --yes electron .`r`n"
        [System.IO.File]::WriteAllText($cmdFallback, $cmdTxt, (New-Object System.Text.UTF8Encoding($false)))
    }
    Write-BsLog "[BOOTSTRAP 1/5] Program Files Sync abgeschlossen: $wxrRoot"
}

# ------------------------------------------------------------------------------
# 2. Auto-Seed CS2 game\csgo\cfg (Reinstall-Safe, User-CFGs strictly preserved!)
# ------------------------------------------------------------------------------
$seedRoot = @(
    (Join-Path $wxrRoot "resources\app\cfg-seed"),
    (Join-Path $PSScriptRoot "..\resources\app\cfg-seed"),
    (Join-Path $PSScriptRoot "..\cfg"),
    "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_PRO_REPO\cfg"
) | Where-Object { $_ -and (Test-Path (Join-Path $_ "valve.rc")) } | Select-Object -First 1

$csgoCfg = $envInfo.CsgoCfgDir
$seededCore = 0
$seededUser = 0
if ($seedRoot -and (Test-Path $csgoCfg)) {
    $valveLive = Join-Path $csgoCfg "valve.rc"
    $r14Live   = Join-Path $csgoCfg "leeted\R14.cfg"
    $needCore  = (-not (Test-Path $valveLive)) -or (-not (Test-Path $r14Live))
    if (-not $needCore) {
        $vRaw = Get-Content $valveLive -Raw -Encoding UTF8
        if ($vRaw -notmatch 'leeted/R14\.cfg') { $needCore = $true }
    }
    if ($needCore) {
        foreach ($topFn in @("valve.rc", "autoexec.cfg", "taktik.html")) {
            if (Copy-Utf8NoBomIfMissing (Join-Path $seedRoot $topFn) (Join-Path $csgoCfg $topFn) -Overwrite) { $seededCore++ }
        }
        $seedLeeted = Join-Path $seedRoot "leeted"
        if (Test-Path $seedLeeted) {
            Get-ChildItem $seedLeeted -Recurse -File | ForEach-Object {
                $rel = $_.FullName.Substring($seedLeeted.Length).TrimStart('\')
                $dst = Join-Path (Join-Path $csgoCfg "leeted") $rel
                if ($rel -ieq "R14_DASHBOARD_LOCK.cfg" -and (Test-Path $dst)) { return }
                if (Copy-Utf8NoBomIfMissing $_.FullName $dst -Overwrite) { $seededCore++ }
            }
        }
    }
    # User folder: ONLY seed missing files — NEVER overwrite existing user crosshairs/sens/options!
    $seedUser = Join-Path $seedRoot "user"
    if (Test-Path $seedUser) {
        Get-ChildItem $seedUser -Recurse -File | ForEach-Object {
            $rel = $_.FullName.Substring($seedUser.Length).TrimStart('\')
            $dst = Join-Path (Join-Path $csgoCfg "user") $rel
            if (Copy-Utf8NoBomIfMissing $_.FullName $dst) { $seededUser++ }
        }
    }
    Write-BsLog "[BOOTSTRAP 2/5] CS2 CFG Check ($csgoCfg): coreSeeded=$seededCore userSeeded=$seededUser"
} else {
    Write-BsLog "[BOOTSTRAP 2/5] CS2 cfg-Ordner noch nicht gefunden ($csgoCfg) — Seed uebersprungen." "Yellow"
}

# ------------------------------------------------------------------------------
# 3. Auto-Heal Scheduled Tasks (Single-Instance Admin Boot + Limited CS2 Launch)
# ------------------------------------------------------------------------------
$dupLnk = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\LEETED Setup.lnk"
if (Test-Path $dupLnk) { Remove-Item $dupLnk -Force -ErrorAction SilentlyContinue }

if ($isAdmin) {
    Disable-ScheduledTask -TaskName "DEVKiTZ_LEETED_v1_33_7_77_Admin_Boot" -ErrorAction SilentlyContinue | Out-Null
    Unregister-ScheduledTask -TaskName "DEVKiTZ_LEETED_v1_33_7_77_Admin_Boot" -Confirm:$false -ErrorAction SilentlyContinue | Out-Null

    $bootExe = Join-Path $wxrRoot "LEETED_wxr.on1.exe"
    if (Test-Path $bootExe) {
        $tWxr = Get-ScheduledTask -TaskName "DEVKiTZ_LEETED_wxr_on1_Admin_Boot" -ErrorAction SilentlyContinue
        $needWxr = (-not $tWxr) -or ($tWxr.Principal.RunLevel -ne 'Highest') -or ($tWxr.Actions[0].Execute -ine $bootExe)
        if ($needWxr) {
            $act = New-ScheduledTaskAction -Execute $bootExe -WorkingDirectory $wxrRoot
            $trg = New-ScheduledTaskTrigger -AtLogOn -User $interactiveUser
            $pri = New-ScheduledTaskPrincipal -UserId $interactiveUser -LogonType Interactive -RunLevel Highest
            $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Seconds 0)
            Register-ScheduledTask -TaskName "DEVKiTZ_LEETED_wxr_on1_Admin_Boot" -Action $act -Trigger $trg -Principal $pri -Settings $set -Force | Out-Null
        } else {
            Enable-ScheduledTask -TaskName "DEVKiTZ_LEETED_wxr_on1_Admin_Boot" -ErrorAction SilentlyContinue | Out-Null
        }
    }

    if (Test-Path $envInfo.SteamExe) {
        $tCs2 = Get-ScheduledTask -TaskName "DEVKiTZ_LEETED_CS2_UserLaunch" -ErrorAction SilentlyContinue
        $needCs2 = (-not $tCs2) -or ($tCs2.Principal.RunLevel -ne 'Limited') -or ($tCs2.Actions[0].Execute -ine $envInfo.SteamExe)
        if ($needCs2) {
            $act = New-ScheduledTaskAction -Execute $envInfo.SteamExe -Argument '-applaunch 730' -WorkingDirectory $envInfo.SteamRoot
            $pri = New-ScheduledTaskPrincipal -UserId $interactiveUser -LogonType Interactive -RunLevel Limited
            $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances Queue -ExecutionTimeLimit (New-TimeSpan -Seconds 0) -StartWhenAvailable:$false
            Register-ScheduledTask -TaskName "DEVKiTZ_LEETED_CS2_UserLaunch" -Action $act -Principal $pri -Settings $set -Force | Out-Null
        } else {
            Enable-ScheduledTask -TaskName "DEVKiTZ_LEETED_CS2_UserLaunch" -ErrorAction SilentlyContinue | Out-Null
        }
    }
    Write-BsLog "[BOOTSTRAP 3/5] Scheduled Tasks geprueft (wxr_on1 Highest + CS2 UserLaunch Limited)"
}

# ------------------------------------------------------------------------------
# 4. Auto-Heal Start Menu, Quick Launch, App Paths & Uninstall Entry (NO Desktop!)
# ------------------------------------------------------------------------------
if ($isAdmin) {
    $smDir = "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\LEETED"
    if (-not (Test-Path $smDir)) { New-Item -ItemType Directory -Path $smDir -Force | Out-Null }
    $qlDir = "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch"
    $wsh = New-Object -ComObject WScript.Shell
    $mainExe = if (Test-Path (Join-Path $wxrRoot "LEETED_wxr.on1.exe")) { Join-Path $wxrRoot "LEETED_wxr.on1.exe" } else { Join-Path $wxrRoot "LEETED_wxr.on1.cmd" }
    $cleanBat = Join-Path $wxrRoot "scripts\dkz-cs2-clean-start.bat"
    $rebootBat = Join-Path $wxrRoot "scripts\dkz-cs2-pro-reboot-button.bat"

    $shortcuts = @(
        @{ Path = (Join-Path $smDir "LEETED R14 PRO (wxr.on1).lnk"); Target = $mainExe; WorkDir = $wxrRoot; Desc = "LEETED R14 PRO wxr.on1 Suite" },
        @{ Path = (Join-Path $smDir "CLEAN + CS2 Start (730).lnk");  Target = $cleanBat; WorkDir = (Join-Path $wxrRoot "scripts"); Desc = "Clean Cache/RAM & Launch CS2" },
        @{ Path = (Join-Path $smDir "LEETED Pro-Gamer Reboot.lnk");  Target = $rebootBat; WorkDir = (Join-Path $wxrRoot "scripts"); Desc = "LEETED Pro-Gamer Reboot" }
    )
    if (Test-Path $qlDir) {
        $shortcuts += @{ Path = (Join-Path $qlDir "LEETED R14 PRO (wxr.on1).lnk"); Target = $mainExe; WorkDir = $wxrRoot; Desc = "LEETED R14 PRO wxr.on1 Suite" }
    }
    foreach ($sc in $shortcuts) {
        if ((Test-Path $sc.Target) -and (-not (Test-Path $sc.Path))) {
            $lnk = $wsh.CreateShortcut($sc.Path)
            $lnk.TargetPath = $sc.Target
            $lnk.WorkingDirectory = $sc.WorkDir
            $lnk.Description = $sc.Desc
            if ($sc.Target -like '*.exe') { $lnk.IconLocation = "$($sc.Target),0" }
            $lnk.Save()
        }
    }

    if (Test-Path (Join-Path $wxrRoot "LEETED_wxr.on1.exe")) {
        $exePath = Join-Path $wxrRoot "LEETED_wxr.on1.exe"
        foreach ($ap in @("LEETED_wxr.on1.exe", "leeted.exe")) {
            $apKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\$ap"
            if (-not (Test-Path $apKey)) {
                New-Item -Path $apKey -Force | Out-Null
                Set-ItemProperty -Path $apKey -Name "(default)" -Value $exePath -Force
                Set-ItemProperty -Path $apKey -Name "Path" -Value $wxrRoot -Force
            }
        }
        $unKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\LEETED_wxr_on1"
        if (-not (Test-Path $unKey)) {
            New-Item -Path $unKey -Force | Out-Null
            Set-ItemProperty -Path $unKey -Name "DisplayName" -Value "LEETED R14 PRO wxr.on1" -Force
            Set-ItemProperty -Path $unKey -Name "DisplayVersion" -Value "1.33.7.014-beta" -Force
            Set-ItemProperty -Path $unKey -Name "Publisher" -Value "DEVKiTZ / LΞΞ7ΞÐ™" -Force
            Set-ItemProperty -Path $unKey -Name "InstallLocation" -Value $wxrRoot -Force
            Set-ItemProperty -Path $unKey -Name "DisplayIcon" -Value $exePath -Force
        }
    }
    Write-BsLog "[BOOTSTRAP 4/5] Startmenue, QuickLaunch, AppPaths & Uninstall geprueft"
}

# ------------------------------------------------------------------------------
# 5. Auto-Heal Firewall (:1337 LAN), Steam Autostart & First-Boot System State
# ------------------------------------------------------------------------------
if ($isAdmin) {
    $fwName = "LEETED R14 PRO Tablet Companion (:1337)"
    if (-not (Get-NetFirewallRule -DisplayName $fwName -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -DisplayName $fwName -Direction Inbound -Action Allow -Protocol TCP -LocalPort 1337 -Profile Private,Domain | Out-Null
    }
}
if (Test-Path $envInfo.SteamExe) {
    $runKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    $curSteamRun = (Get-ItemProperty $runKey -Name "Steam" -ErrorAction SilentlyContinue).Steam
    $wantSteamRun = "`"$($envInfo.SteamExe)`" -silent"
    if ($curSteamRun -ne $wantSteamRun) {
        Set-ItemProperty -Path $runKey -Name "Steam" -Value $wantSteamRun -Force
    }
}

$leetedReg = "HKCU:\Software\LEETED\Netcode"
if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }
$regProps = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
if ($ApplySystemState -or ($regProps.Bootstrapped -ne 1)) {
    $restorePs1 = Join-Path $PSScriptRoot "dkz-cs2-pro-restore.ps1"
    if (Test-Path $restorePs1) {
        # Guard against recursion when restore calls bootstrap
        Set-ItemProperty -Path $leetedReg -Name "Bootstrapped" -Value 1 -Type DWord -Force
        if (-not $env:LEETED_IN_RESTORE) {
            $env:LEETED_IN_RESTORE = "1"
            & $restorePs1 -Silent
            Remove-Item Env:LEETED_IN_RESTORE -ErrorAction SilentlyContinue
        }
    } else {
        Set-ItemProperty -Path $leetedReg -Name "Bootstrapped" -Value 1 -Type DWord -Force
    }
}
Write-BsLog "[BOOTSTRAP 5/5] Firewall (:1337), Steam-Autostart & First-Boot State OK!"
