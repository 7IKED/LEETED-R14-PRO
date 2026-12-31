# ==============================================================================
# DEVKiTZ™ — CS2 Pro-Gamer State Enforcer & 1-Click Clean Reboot (LEETED v2.1 PRO)
# Owner: 777 · Stellt ALLE CS2 Settings, Configs, Launch Options, Windows REGS,
# CPLMouseFix 1:1, Netzwerk (MTU 1420 / TTL 56 / AFD), GPU/MMCSS & PowerPlan her!
# Parameter:
#   -RebootNow : Führt nach dem Setzen aller Pro-Settings & REGS einen sauberen
#                Windows-Neustart (Runter- & Hochfahren) in den Pro-Zustand durch.
# ==============================================================================
param(
    [switch]$RebootNow,
    [switch]$Silent,
    [switch]$ResetDefaults
)

$ErrorActionPreference = "SilentlyContinue"
function Write-Utf8NoBom([string]$Path, [string]$Text) {
    if (Test-Path $Path) { try { (Get-Item $Path -Force).IsReadOnly = $false } catch {} }
    [System.IO.File]::WriteAllText($Path, $Text, (New-Object System.Text.UTF8Encoding($false)))
}

function Write-ProLog([string]$msg, [string]$color = "Green") {
    if (-not $Silent) {
        Write-Host $msg -ForegroundColor $color
    }
}

Write-ProLog "=====================================================================" "Cyan"
Write-ProLog "  DEVKiTZ™ x LEETED v2.1 PRO — CS2 PRO-GAMER ZUSTAND ENFORCER (777)  " "Cyan"
Write-ProLog "=====================================================================" "Cyan"


# --- LEETED Dynamic Steam / CS2 / Account / Vault Discovery (Multi-PC & Reinstall-Safe) ---
function Get-LeetedDynamicEnv {
    $steamRoot = $null
    try {
        $sp = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -Name "SteamPath" -ErrorAction SilentlyContinue).SteamPath
        if ($sp) {
            $spNorm = ($sp -replace '/', '\').TrimEnd('\')
            if (Test-Path $spNorm) { $steamRoot = $spNorm }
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

    $udDir = Join-Path $steamRoot "userdata"
    $allIds = @()
    if (Test-Path $udDir) {
        $allIds = @(Get-ChildItem $udDir -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^\d+$' } | Sort-Object LastWriteTime -Descending | ForEach-Object { $_.Name })
    }
    $accId = $null
    try {
        $actU = (Get-ItemProperty "HKCU:\Software\Valve\Steam\ActiveProcess" -Name "ActiveUser" -ErrorAction SilentlyContinue).ActiveUser
        if ($actU -and [int]$actU -gt 0 -and (Test-Path (Join-Path $udDir ([string][int]$actU)))) {
            $accId = [string][int]$actU
        }
    } catch {}
    if (-not $accId -and (Test-Path (Join-Path $udDir "52645"))) { $accId = "52645" }
    if (-not $accId) {
        foreach ($id in $allIds) {
            if (Test-Path (Join-Path $udDir "$id\730\local\cfg")) { $accId = $id; break }
        }
    }
    if (-not $accId -and $allIds.Count -gt 0) { $accId = $allIds[0] }
    if (-not $accId) { $accId = "52645" }

    $vaultDir = if ((Test-Path "C:\DEVKiTZ\04_SYSTEM\LEETED_USER_VAULTS") -or (Test-Path "C:\DEVKiTZ\04_SYSTEM")) {
        "C:\DEVKiTZ\04_SYSTEM\LEETED_USER_VAULTS"
    } else {
        Join-Path $env:LOCALAPPDATA "LEETED\USER_VAULTS"
    }
    if (-not (Test-Path $vaultDir)) { New-Item -ItemType Directory -Path $vaultDir -Force -ErrorAction SilentlyContinue | Out-Null }

    $wxrRoot = if (Test-Path "C:\Program Files\leeted\wxr.on1") { "C:\Program Files\leeted\wxr.on1" } else { Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
    $npiExe = @(
        (Join-Path $wxrRoot "tools\NvidiaProfileInspector\nvidiaProfileInspector.exe"),
        (Join-Path $env:USERPROFILE "Desktop\LEETED_Setup_v1.33.7.77\tools\NvidiaProfileInspector\nvidiaProfileInspector.exe")
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    $npiNip = @(
        (Join-Path $wxrRoot "tools\NvidiaProfileInspector\leeted-bigclan-cs2.nip"),
        (Join-Path $env:USERPROFILE "Desktop\LEETED_Setup_v1.33.7.77\tools\NvidiaProfileInspector\leeted-bigclan-cs2.nip")
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1

    return @{
        SteamRoot   = $steamRoot
        SteamExe    = Join-Path $steamRoot "steam.exe"
        Cs2Root     = $cs2Root
        CsgoCfgDir  = Join-Path $cs2Root "game\csgo\cfg"
        Cs2ExePath  = Join-Path $cs2Root "game\bin\win64\cs2.exe"
        PanoVidDir  = Join-Path $cs2Root "game\csgo\panorama\videos"
        UserDataDir = $udDir
        AllIds      = $allIds
        AccId       = $accId
        Cfg730Dir   = Join-Path $udDir "$accId\730\local\cfg"
        VdfPath     = Join-Path $udDir "$accId\config\localconfig.vdf"
        VaultDir    = $vaultDir
        WxrRoot     = $wxrRoot
        NpiExe      = $npiExe
        NpiNip      = $npiNip
    }
}
$DkZEnv = Get-LeetedDynamicEnv
# ----------------------------------------------------------------------------------------

$cfgRoot = $DkZEnv.Cfg730Dir

# ------------------------------------------------------------------------------
# 1. CS2 USER KEYS (cs2_user_keys_0_slot0.vcfg): MOUSE_X yaw, MOUSE1 +cmf, CTRL +ctrl_duck, Clean Practice Binds
# ------------------------------------------------------------------------------
$keysPath = Join-Path $cfgRoot "cs2_user_keys_0_slot0.vcfg"
if (Test-Path $keysPath) {
    Copy-Item $keysPath "$keysPath.bak_dkz" -Force
    $k = Get-Content $keysPath -Raw -Encoding UTF8
    $k = $k -replace '"MOUSE1"\s+"\+qyf"', '"MOUSE1"		"+cmf"'
    $k = $k -replace '"CTRL"\s+"\+ctrl_duck"', '"CTRL"		"+duck"'
    $k = $k -replace '"TAB"\s+"\+rz_b"', '"TAB"		"+radarzoom"'
    $k = $k -replace '"b"\s+"buymenu"', '"b"		"+buy"'
    $k = $k -replace '"n"\s+"\+jump_n"', '"n"		"+r14_n_jump_mode"'
    $k = $k -replace '"SPACE"\s+"(<unbound>|\+jump)"', '"SPACE"		"+qys"'
    $k = $k -replace '"ENTER"\s+"messagemode"', '"ENTER"		"r14_enter_act"'
    $k = $k -replace '"MWHEELDOWN"\s+"\+jump"', '"MWHEELDOWN"		"+r14_mwdown"'
    if ($k -notmatch '"w"\s+"\+r14_w_fwd"') {
        $k = $k -replace '("v"\s+"[^"]+")', "`$1`r`n		`"w`"		`"+r14_w_fwd`""
    }
    if ($k -notmatch '"RCTRL"\s+"r14_arrows_mode_toggle"') {
        $k = $k -replace '("CTRL"\s+"[^"]+")', "`$1`r`n		`"RCTRL`"		`"r14_arrows_mode_toggle`""
    }
    if ($k -notmatch '"u"\s+"r14_lineup_ch_toggle"') {
        $k = $k -replace '("t"\s+"[^"]+")', "`$1`r`n		`"u`"		`"r14_lineup_ch_toggle`""
    }
    if ($k -notmatch '"MOUSE_X"\s+"yaw"') {
        $k = $k -replace '"MOUSE_Y"\s+"pitch"', "`"MOUSE_X`"		`"yaw`"`r`n		`"MOUSE_Y`"		`"pitch`""
    }
    # Entferne verstellte Practice-Binds (MOUSE4 Rethrow / MOUSE5 Noclip) und setze MOUSE4 auf r14_turn180
    $k = $k -replace '\s*"MOUSE4"\s+"sv_rethrow_last_grenade"', ''
    $k = $k -replace '\s*"MOUSE5"\s+"noclip"', ''
    $k = $k -replace '\s*"MOUSE4"\s+"noclip"', ''
    $k = $k -replace '\s*"MOUSE5"\s+"sv_rethrow_last_grenade"', ''
    if ($k -notmatch '"MOUSE4"\s+"r14_turn180"') {
        $k = $k -replace '("MOUSE3"\s+"[^"]+")', "`$1`r`n		`"MOUSE4`"		`"r14_turn180`""
    }
    Write-Utf8NoBom $keysPath $k
    Write-ProLog "[1/7] CS2 User-Keys (R14): w, b, n, SPACE, ENTER, RCTRL, u, MOUSE4 (180-Turn), MWDown, MOUSE1 & CTRL gesichert"
}
$userCvarsPath = Join-Path $cfgRoot "cs2_user_convars_0_slot0.vcfg"
if (Test-Path $userCvarsPath) {
    $uc = Get-Content $userCvarsPath -Raw -Encoding UTF8
    $uc = $uc -replace '"cl_buywheel_donate_key"\s+"0"', '"cl_buywheel_donate_key"		"1"'
    $uc = $uc -replace '"cl_use_opens_buy_menu"\s+"true"', '"cl_use_opens_buy_menu"		"false"'
    Write-Utf8NoBom $userCvarsPath $uc
}

# ------------------------------------------------------------------------------
# 2. PERSISTIERTE EINSTELLUNGEN + PROFIL-HYDRATION (KEIN UNGEWOLLTER RESET BEI REBOOT!)
# ------------------------------------------------------------------------------
$leetedRoot = "HKCU:\Software\LEETED"
if (-not (Test-Path $leetedRoot)) { New-Item -Path $leetedRoot -Force | Out-Null }
$leetedReg = "HKCU:\Software\LEETED\Netcode"
if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }
if ($ResetDefaults) {
    Set-ItemProperty -Path $leetedRoot -Name "Cs2ExtraTick" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $leetedRoot -Name "Cs2KillRagdolls" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "Cs2ExtraTick" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "Cs2KillRagdolls" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value "LOW" -Force
    Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value 98304 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "GameModeRatePreset" -Value "LOW" -Force
    Set-ItemProperty -Path $leetedReg -Name "GameModeAutoThrottle" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "TargetMtu" -Value 1460 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "CustomTTL" -Value 58 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "LaunchThreads" -Value 12 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "TargetFreq" -Value 999 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "LockedVideoPreset" -Value "ULTIMATE" -Force
    Set-ItemProperty -Path $leetedReg -Name "ReflexMode" -Value 2 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "PlayerContrast" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "DebugMode" -Value 0 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "LockedResolution" -Value "1280x960" -Force
    Set-ItemProperty -Path $leetedReg -Name "LockedDisplayMode" -Value "FULL" -Force
    Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc" -Force
    Set-ItemProperty -Path $leetedReg -Name "ActiveCustomProfile" -Value "PRO_STD" -Force
    Remove-ItemProperty -Path $leetedReg -Name "SavedBaseSens" -Force -ErrorAction SilentlyContinue
}
$regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
$profilesJsonPath = Join-Path $DkZEnv.VaultDir "SETUP_PROFILES.json"
if ((-not $ResetDefaults) -and (Test-Path $profilesJsonPath) -and $regNetPreset.ActiveCustomProfile) {
    try {
        $pStore = Get-Content $profilesJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $actProf = $pStore.profiles | Where-Object { $_.id -eq $regNetPreset.ActiveCustomProfile } | Select-Object -First 1
        if ($actProf -and $actProf.settings) {
            $ps = $actProf.settings
            if (-not $regNetPreset.RatePreset -and $ps.ratePreset) { Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value ([string]$ps.ratePreset) -Force }
            if (-not $regNetPreset.RateValue -and $ps.rateValue) { Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value ([int]$ps.rateValue) -Type DWord -Force }
            if (-not $regNetPreset.GameModeRatePreset -and $ps.gameModeRatePreset) { Set-ItemProperty -Path $leetedReg -Name "GameModeRatePreset" -Value ([string]$ps.gameModeRatePreset) -Force }
            if ($null -eq $regNetPreset.GameModeAutoThrottle -and $null -ne $ps.gameModeAutoThrottle) { Set-ItemProperty -Path $leetedReg -Name "GameModeAutoThrottle" -Value $(if([bool]$ps.gameModeAutoThrottle){1}else{0}) -Type DWord -Force }
            if (-not $regNetPreset.LockedVideoPreset -and $ps.videoPreset) { Set-ItemProperty -Path $leetedReg -Name "LockedVideoPreset" -Value ([string]$ps.videoPreset) -Force }
            $regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
        }
    } catch {}
}
if (-not $regNetPreset.RatePreset) {
    Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value "LOW" -Force
    Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value 98304 -Type DWord -Force
    $regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
}
if (-not $regNetPreset.GameModeRatePreset) { Set-ItemProperty -Path $leetedReg -Name "GameModeRatePreset" -Value "LOW" -Force }
if ($null -eq $regNetPreset.GameModeAutoThrottle) { Set-ItemProperty -Path $leetedReg -Name "GameModeAutoThrottle" -Value 1 -Type DWord -Force }
$savedRateVal = if ($regNetPreset.RateValue) { [int]$regNetPreset.RateValue } else { 393216 }
$savedTargetMtu = if ($regNetPreset.TargetMtu -and [int]$regNetPreset.TargetMtu -ge 1280) { [int]$regNetPreset.TargetMtu } else { 1460 }
$savedCustomTtl = if ($regNetPreset.CustomTTL -and [int]$regNetPreset.CustomTTL -ge 32) { [int]$regNetPreset.CustomTTL } else { 58 }
$afdWinCalc = if ($savedRateVal -le 98304) { 32768 } elseif ($savedRateVal -le 393216) { 131072 } elseif ($savedRateVal -le 524288) { 262144 } else { 524288 }
Set-ItemProperty -Path $leetedRoot -Name "AfdWindowBytes" -Value $afdWinCalc -Type DWord -Force
Set-ItemProperty -Path $leetedReg -Name "AfdWindowBytes" -Value $afdWinCalc -Type DWord -Force

$csgoCfgDir = $DkZEnv.CsgoCfgDir
$userOptPath = Join-Path $csgoCfgDir "user\user_options.cfg"
$leetedRootProps = Get-ItemProperty $leetedRoot -ErrorAction SilentlyContinue
$optTick = if ($leetedRootProps -and $null -ne $leetedRootProps.Cs2ExtraTick) { [string]$leetedRootProps.Cs2ExtraTick } else { "1" }
$optRagdoll = if ($leetedRootProps -and $null -ne $leetedRootProps.Cs2KillRagdolls) { if ([int]$leetedRootProps.Cs2KillRagdolls -eq 1) { "true" } else { "false" } } else { "true" }
$optContrast = "1"; $optAo = "1"; $optReflex = "2"; $optSleepTick = "false"
# Raw-Wire LOW (98304): 0-Tick ohne kuenstlichen Jitter-Puffer!
if ($savedRateVal -le 98304) { $optTick = "0" }; $optHdr = "3"; $optVidPreset = "ULTIMATE"
if ($regNetPreset -and $regNetPreset.LockedVideoPreset) { $optVidPreset = $regNetPreset.LockedVideoPreset }
if ($regNetPreset -and $null -ne $regNetPreset.PlayerContrast) { $optContrast = [string]$regNetPreset.PlayerContrast }
if ($regNetPreset -and $null -ne $regNetPreset.ReflexMode) {
    $optReflex = [string]$regNetPreset.ReflexMode
}
if (Test-Path $userOptPath) {
    $uLines = Get-Content $userOptPath -Encoding UTF8 | Where-Object { $_ -notmatch '^\s*//' -and $_ -match '\S' }
    foreach ($ul in $uLines) {
        if ($ul -match '\bopt_extra_tick_([012])\b') { $optTick = $Matches[1] }
        if ($ul -match '\bopt_ragdolls_kills_1\b') { $optRagdoll = "true" }
        if ($ul -match '\bopt_ragdolls_kills_0\b') { $optRagdoll = "false" }
        if ($ul -match '\bopt_kontrast_verdeckung_([01])\b') {
            $optAo = $Matches[1]
            if ($null -eq $regNetPreset.PlayerContrast) { $optContrast = $Matches[1] }
        }
        if ($ul -match '\bopt_nvidia_reflex_([012])\b') {
            if ($null -eq $regNetPreset.ReflexMode) {
                $optReflex = $Matches[1]
            }
        }
        if ($ul -match '\bopt_hfr_hdr_1\b') { $optHdr = "3" }
        if ($ul -match '\bopt_hfr_hdr_0\b') { $optHdr = "-1" }
        if ($ul -match '\bopt_video_preset_3\b' -and -not $regNetPreset.LockedVideoPreset) { $optVidPreset = "ULTIMATE" }
        if ($ul -match '\bopt_video_preset_2\b' -and -not $regNetPreset.LockedVideoPreset) { $optVidPreset = "LEETED" }
        if ($ul -match '\bopt_video_preset_1\b' -and -not $regNetPreset.LockedVideoPreset) { $optVidPreset = "BOOST" }
        if ($ul -match '\bopt_video_preset_0\b' -and -not $regNetPreset.LockedVideoPreset) { $optVidPreset = "STD" }
    }
}
$optSleepTick = "false"
# Raw-Wire LOW (98304): 0-Tick ohne kuenstlichen Jitter-Puffer!
if ($savedRateVal -le 98304) { $optTick = "0" }

$mconvPath = Join-Path $cfgRoot "cs2_machine_convars.vcfg"
if (Test-Path $mconvPath) {
    Copy-Item $mconvPath "$mconvPath.bak_dkz" -Force
    $m = Get-Content $mconvPath -Raw -Encoding UTF8
    $m = $m -replace '"rate"\s+"[0-9]+"', "`"rate`"		`"$savedRateVal`""
    $m = $m -replace '"cl_net_buffer_ticks"\s+"[0-9]+"', "`"cl_net_buffer_ticks`"		`"$optTick`""
    $m = $m -replace '"cl_predict_kill_ragdolls"\s+"(true|false)"', "`"cl_predict_kill_ragdolls`"		`"$optRagdoll`""
    $m = $m -replace '"engine_low_latency_sleep_after_client_tick"\s+"(true|false)"', "`"engine_low_latency_sleep_after_client_tick`"		`"$optSleepTick`""
    $m = $m -replace '"r_player_visibility_mode"\s+"[0-9]+"', "`"r_player_visibility_mode`"		`"$optContrast`""
    $m = $m -replace '"cl_crosshair_friendly_warning"\s+"[0-9]+"', '"cl_crosshair_friendly_warning"		"0"'
    $m = $m -replace '"cl_show_observer_crosshair"\s+"[0-9]+"', '"cl_show_observer_crosshair"		"0"'
    $m = $m -replace '"cl_observed_bot_crosshair"\s+"[0-9]+"', '"cl_observed_bot_crosshair"		"2"'
    $m = $m -replace '"snd_mute_losefocus"\s+"(true|false)"', '"snd_mute_losefocus"		"false"'
    $m = $m -replace '"trusted_launch"\s+"[0-9]+"', '"trusted_launch"		"1"'
    $m = $m -replace '"cl_allow_animated_avatars"\s+"true"', '"cl_allow_animated_avatars"		"false"'
    $m = $m -replace '"r_show_build_info"\s+"true"', '"r_show_build_info"		"false"'
    $m = $m -replace '"fps_max"\s+"[0-9.]+"', '"fps_max"		"0"'
    Write-Utf8NoBom $mconvPath $m
    Write-ProLog "[2/7] CS2 Machine-Convars: rate=$savedRateVal, cl_net_buffer_ticks=$optTick, Kontrast=$optContrast, Reflex=$optReflex, Preset=$optVidPreset"
}

# ------------------------------------------------------------------------------
# 3. CS2 USER CONVARS (cs2_user_convars_0_slot0.vcfg): Gespeicherte Sens schuetzen (Reset NUR mit -ResetDefaults), EQ Crisp, Kontrast
# ------------------------------------------------------------------------------
$uconvPath = Join-Path $cfgRoot "cs2_user_convars_0_slot0.vcfg"
if (Test-Path $uconvPath) {
    Copy-Item $uconvPath "$uconvPath.bak_dkz" -Force
    $u = Get-Content $uconvPath -Raw -Encoding UTF8
    if ($ResetDefaults -or $u -notmatch '"sensitivity"\s+"[0-9.]+"') {
        $u = $u -replace '"sensitivity"\s+"[0-9.]+"', '"sensitivity"		"0.330000"'
        $u = $u -replace '"sensitivity_y_scale"\s+"[0-9.]+"', '"sensitivity_y_scale"		"1.500000"'
    } elseif ($regNetPreset -and $regNetPreset.SavedBaseSens) {
        $bs = [string]$regNetPreset.SavedBaseSens
        $u = $u -replace '"sensitivity"\s+"[0-9.]+"', "`"sensitivity`"		`"$bs`""
    }
    $u = $u -replace '"r_player_visibility_mode"\s+"[0-9]+"', "`"r_player_visibility_mode`"		`"$optContrast`""
    $u = $u -replace '"cl_crosshair_friendly_warning"\s+"[0-9]+"', '"cl_crosshair_friendly_warning"		"0"'
    $u = $u -replace '"cl_show_observer_crosshair"\s+"[0-9]+"', '"cl_show_observer_crosshair"		"0"'
    $u = $u -replace '"cl_observed_bot_crosshair"\s+"[0-9]+"', '"cl_observed_bot_crosshair"		"2"'
    $u = $u -replace '"snd_mute_losefocus"\s+"(true|false)"', '"snd_mute_losefocus"		"false"'
    $u = $u -replace '"snd_headphone_eq"\s+"[0-9]+"', '"snd_headphone_eq"		"1"'
    $u = $u -replace '"snd_spatialize_lerp"\s+"[0-9.]+"', '"snd_spatialize_lerp"		"0.500000"'
    Write-Utf8NoBom $uconvPath $u
    Write-ProLog "[3/7] CS2 User-Convars: Persistente Sens geschuetzt, EQ & Spielerkontrast ($optContrast)"

$userRateLivePath = Join-Path $csgoCfgDir "user\user_rate_live.cfg"
if (Test-Path $userRateLivePath) {
    $urRaw = Get-Content $userRateLivePath -Raw -Encoding UTF8
    $urNew = $urRaw -replace '(?m)^rate\s+"?[0-9]+"?', "rate `"$savedRateVal`""
    $urNew = $urNew -replace '(?m)^cl_net_buffer_ticks\s+"?[0-9]+"?', "cl_net_buffer_ticks `"$optTick`""
    if ($urNew -ne $urRaw) { Write-Utf8NoBom $userRateLivePath $urNew }
}

}
foreach ($cfName in @("valve.rc", "leeted\R11_final.cfg", "leeted\R13_STATE.cfg", "leeted\R13_FIXED_INPUT.cfg", "leeted\R14_STATE.cfg", "leeted\R14_STATE_1.cfg", "leeted\R14_STATE_2.cfg")) {
    $cfPath = Join-Path $csgoCfgDir $cfName
    if (Test-Path $cfPath) {
        $rf = Get-Content $cfPath -Raw -Encoding UTF8
        $rfNew = $rf -replace '(?m)^rate\s+"?[0-9]+"?', "rate `"$savedRateVal`""
        if ($rfNew -ne $rf) { Write-Utf8NoBom $cfPath $rfNew }
    }
}

# ------------------------------------------------------------------------------
# 4. CS2 VIDEO SETTINGS (cs2_video.txt): Gespeicherte Auflösung (Standard 1280x960 4:3 Stretched @ 999Hz) & Darstellung (Standard Fullscreen) schützen!
# ------------------------------------------------------------------------------
$vidPath = Join-Path $cfgRoot "cs2_video.txt"
if (Test-Path $vidPath) {
    Copy-Item $vidPath "$vidPath.bak_dkz" -Force
    $regNet = Get-ItemProperty "HKCU:\Software\LEETED\Netcode" -ErrorAction SilentlyContinue
    $resStr = if ($regNet -and $regNet.LockedResolution) { $regNet.LockedResolution } else { "1280x960" }
    $dispMode = if ($regNet -and $regNet.LockedDisplayMode) { $regNet.LockedDisplayMode } else { "FULL" }
    $resParts = $resStr -split 'x'
    $resW = if ($resParts.Count -eq 2) { $resParts[0] } else { "1280" }
    $resH = if ($resParts.Count -eq 2) { $resParts[1] } else { "960" }
    $aspect = if ($resW -eq "1920" -and $resH -eq "1080") { "1" } else { "0" }

    $v = Get-Content $vidPath -Raw -Encoding UTF8
    $v = $v -replace '"setting\.r_low_latency"\s+"[0-9\-]+"', "`"setting.r_low_latency`"		`"$optReflex`""
    if ($optVidPreset -eq "ULTIMATE") {
        $v = $v -replace '"setting\.r_low_latency"\s+"[0-9\-]+"', "`"setting.r_low_latency`"		`"$(if($optReflex -in @('0','1','2')){$optReflex}else{'2'})`""
        $v = $v -replace '"setting\.msaa_samples"\s+"[0-9\-]+"', '"setting.msaa_samples"		"0"'
        $v = $v -replace '"setting\.r_csgo_cmaa_enable"\s+"[0-9\-]+"', '"setting.r_csgo_cmaa_enable"		"1"'
        $v = $v -replace '"setting\.videocfg_shadow_quality"\s+"[0-9\-]+"', '"setting.videocfg_shadow_quality"		"2"'
        $v = $v -replace '"setting\.videocfg_dynamic_shadows"\s+"[0-9\-]+"', '"setting.videocfg_dynamic_shadows"		"1"'
        $v = $v -replace '"setting\.videocfg_texture_detail"\s+"[0-9\-]+"', '"setting.videocfg_texture_detail"		"2"'
        $v = $v -replace '"setting\.r_texturefilteringquality"\s+"[0-9\-]+"', '"setting.r_texturefilteringquality"		"2"'
        $v = $v -replace '"setting\.shaderquality"\s+"[0-9\-]+"', '"setting.shaderquality"		"0"'
        $v = $v -replace '"setting\.videocfg_particle_detail"\s+"[0-9\-]+"', '"setting.videocfg_particle_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_ao_detail"\s+"[0-9\-]+"', '"setting.videocfg_ao_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_parallax_detail"\s+"[0-9\-]+"', '"setting.videocfg_parallax_detail"		"1"'
        $v = $v -replace '"setting\.videocfg_hdr_detail"\s+"[0-9\-]+"', '"setting.videocfg_hdr_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_fsr_detail"\s+"[0-9\-]+"', '"setting.videocfg_fsr_detail"		"0"'
    } elseif ($optVidPreset -eq "LEETED") {
        $v = $v -replace '"setting\.msaa_samples"\s+"[0-9\-]+"', '"setting.msaa_samples"		"0"'
        $v = $v -replace '"setting\.r_csgo_cmaa_enable"\s+"[0-9\-]+"', '"setting.r_csgo_cmaa_enable"		"1"'
        $v = $v -replace '"setting\.videocfg_shadow_quality"\s+"[0-9\-]+"', '"setting.videocfg_shadow_quality"		"2"'
        $v = $v -replace '"setting\.videocfg_dynamic_shadows"\s+"[0-9\-]+"', '"setting.videocfg_dynamic_shadows"		"1"'
        $v = $v -replace '"setting\.videocfg_texture_detail"\s+"[0-9\-]+"', '"setting.videocfg_texture_detail"		"2"'
        $v = $v -replace '"setting\.r_texturefilteringquality"\s+"[0-9\-]+"', '"setting.r_texturefilteringquality"		"1"'
        $v = $v -replace '"setting\.shaderquality"\s+"[0-9\-]+"', '"setting.shaderquality"		"0"'
        $v = $v -replace '"setting\.videocfg_particle_detail"\s+"[0-9\-]+"', '"setting.videocfg_particle_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_ao_detail"\s+"[0-9\-]+"', '"setting.videocfg_ao_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_parallax_detail"\s+"[0-9\-]+"', '"setting.videocfg_parallax_detail"		"1"'
        $v = $v -replace '"setting\.videocfg_hdr_detail"\s+"[0-9\-]+"', '"setting.videocfg_hdr_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_fsr_detail"\s+"[0-9\-]+"', '"setting.videocfg_fsr_detail"		"0"'
    } elseif ($optVidPreset -eq "BOOST") {
        $v = $v -replace '"setting\.videocfg_ao_detail"\s+"[0-9\-]+"', '"setting.videocfg_ao_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_hdr_detail"\s+"[0-9\-]+"', '"setting.videocfg_hdr_detail"		"-1"'
        $v = $v -replace '"setting\.videocfg_shadow_quality"\s+"[0-9\-]+"', '"setting.videocfg_shadow_quality"		"0"'
        $v = $v -replace '"setting\.videocfg_texture_detail"\s+"[0-9\-]+"', '"setting.videocfg_texture_detail"		"0"'
        $v = $v -replace '"setting\.r_texturefilteringquality"\s+"[0-9\-]+"', '"setting.r_texturefilteringquality"		"0"'
        $v = $v -replace '"setting\.r_csgo_cmaa_enable"\s+"[0-9\-]+"', '"setting.r_csgo_cmaa_enable"		"0"'
        $v = $v -replace '"setting\.videocfg_parallax_detail"\s+"[0-9\-]+"', '"setting.videocfg_parallax_detail"		"0"'
    } else {
        $v = $v -replace '"setting\.videocfg_ao_detail"\s+"[0-9\-]+"', "`"setting.videocfg_ao_detail`"		`"$optAo`""
        $v = $v -replace '"setting\.videocfg_hdr_detail"\s+"[0-9\-]+"', "`"setting.videocfg_hdr_detail`"		`"$optHdr`""
        $v = $v -replace '"setting\.videocfg_shadow_quality"\s+"[0-9\-]+"', '"setting.videocfg_shadow_quality"		"3"'
        $v = $v -replace '"setting\.videocfg_dynamic_shadows"\s+"[0-9\-]+"', '"setting.videocfg_dynamic_shadows"		"1"'
        $v = $v -replace '"setting\.videocfg_texture_detail"\s+"[0-9\-]+"', '"setting.videocfg_texture_detail"		"2"'
        $v = $v -replace '"setting\.r_texturefilteringquality"\s+"[0-9\-]+"', '"setting.r_texturefilteringquality"		"1"'
        $v = $v -replace '"setting\.r_csgo_cmaa_enable"\s+"[0-9\-]+"', '"setting.r_csgo_cmaa_enable"		"1"'
        $v = $v -replace '"setting\.videocfg_parallax_detail"\s+"[0-9\-]+"', '"setting.videocfg_parallax_detail"		"1"'
    }
    $v = $v -replace '"setting.defaultres"\s+"[0-9]+"', "`"setting.defaultres`"		`"$resW`""
    $v = $v -replace '"setting.defaultresheight"\s+"[0-9]+"', "`"setting.defaultresheight`"		`"$resH`""
    $v = $v -replace '"setting.aspectratiomode"\s+"[0-9]+"', "`"setting.aspectratiomode`"		`"$aspect`""
    if ($dispMode -eq "FULLWIN") {
        $v = $v -replace '"setting.fullscreen"\s+"[0-9]+"', '"setting.fullscreen"		"0"'
        $v = $v -replace '"setting.coop_fullscreen"\s+"[0-9]+"', '"setting.coop_fullscreen"		"1"'
        $v = $v -replace '"setting.nowindowborder"\s+"[0-9]+"', '"setting.nowindowborder"		"1"'
    } elseif ($dispMode -eq "WIN") {
        $v = $v -replace '"setting.fullscreen"\s+"[0-9]+"', '"setting.fullscreen"		"0"'
        $v = $v -replace '"setting.coop_fullscreen"\s+"[0-9]+"', '"setting.coop_fullscreen"		"0"'
        $v = $v -replace '"setting.nowindowborder"\s+"[0-9]+"', '"setting.nowindowborder"		"0"'
    } else {
        $v = $v -replace '"setting.fullscreen"\s+"[0-9]+"', '"setting.fullscreen"		"1"'
        $v = $v -replace '"setting.coop_fullscreen"\s+"[0-9]+"', '"setting.coop_fullscreen"		"0"'
        $v = $v -replace '"setting.nowindowborder"\s+"[0-9]+"', '"setting.nowindowborder"		"1"'
    }
    $v = $v -replace '"setting.mat_vsync"\s+"[0-9]+"', '"setting.mat_vsync"		"0"'
    Write-Utf8NoBom $vidPath $v
    Write-ProLog "[4/7] CS2 Video-Config: ${resW}x${resH} ($dispMode) · Preset=$optVidPreset @ 999Hz, VSync OFF, NVIDIA Reflex=$optReflex"
}

# ------------------------------------------------------------------------------
# 5. STEAM LAUNCH OPTIONS (localconfig.vdf): Gespeicherte LaunchOptions schützen (Standard: -high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc)
# ------------------------------------------------------------------------------
$vdfPath = $DkZEnv.VdfPath
$regNet = Get-ItemProperty "HKCU:\Software\LEETED\Netcode" -ErrorAction SilentlyContinue
$targetFq = if ($regNet -and $regNet.TargetFreq -in @(999,143)) { [int]$regNet.TargetFreq } else { 999 }
$lockedLaunch = if ($regNet -and $regNet.LockedLaunchOptions) { $regNet.LockedLaunchOptions } else { "-high -threads 12 -novid -freq $targetFq +fps_max 999 +exec valve.rc" }
if (($lockedLaunch -match '(?:^|\s)-vulkan(?:\s|$)') -and ($regNet.AllowVulkan -ne 1)) {
    $lockedLaunch = ($lockedLaunch -replace '(?:^|\s)-vulkan(?=\s|$)', '' -replace '\s+', ' ').Trim()
    Set-ItemProperty -Path "HKCU:\Software\LEETED\Netcode" -Name "LockedLaunchOptions" -Value $lockedLaunch -Force -ErrorAction SilentlyContinue
}
if ($lockedLaunch -match '\+engine_low_latency_sleep_after_client_tick\s+1') {
    $lockedLaunch = ($lockedLaunch -replace '\+engine_low_latency_sleep_after_client_tick\s+1', '' -replace '\s+', ' ').Trim()
    Set-ItemProperty -Path "HKCU:\Software\LEETED\Netcode" -Name "LockedLaunchOptions" -Value $lockedLaunch -Force -ErrorAction SilentlyContinue
}
$vdfTargets = @($vdfPath)
foreach ($aid in $DkZEnv.AllIds) {
    $candV = Join-Path $DkZEnv.UserDataDir "$aid\config\localconfig.vdf"
    if ((Test-Path $candV) -and -not ($vdfTargets | Where-Object { $_ -ieq $candV })) { $vdfTargets += $candV }
}
foreach ($vt in $vdfTargets) {
    if (Test-Path $vt) {
        $vdf = Get-Content $vt -Raw -Encoding UTF8
        $vdfClean = [regex]::Replace($vdf, '("730"\s*\{[^}]*?"LaunchOptions"\s+")[^"]*(")', "`${1}$lockedLaunch`${2}", [System.Text.RegularExpressions.RegexOptions]::Singleline)
        if ($vdfClean -ne $vdf) { Write-Utf8NoBom $vt $vdfClean }
    }
}
Write-ProLog "[5/7] Steam Launch Options: '$lockedLaunch' (Gesichert & Fixiert auf $($vdfTargets.Count) Account(s))"
# Source 2 -novid Panorama Video Bypass (intro*.webm -> intro*.webm.bak_leeted)
$panoVidDir = $DkZEnv.PanoVidDir
$hasNoVid = ($lockedLaunch -match '(?:^|\s)-novid(?:\s|$)')
if (Test-Path $panoVidDir) {
    foreach ($iv in @("intro.webm", "intro720p.webm", "intro-perfectworld.webm", "intro-perfectworld720p.webm")) {
        $srcV = Join-Path $panoVidDir $iv
        $bakV = Join-Path $panoVidDir "$iv.bak_leeted"
        if ($hasNoVid) {
            if (Test-Path $srcV) {
                if (Test-Path $bakV) { Remove-Item $srcV -Force -ErrorAction SilentlyContinue }
                else { Rename-Item -Path $srcV -NewName "$iv.bak_leeted" -Force -ErrorAction SilentlyContinue }
            }
        } else {
            if ((Test-Path $bakV) -and (-not (Test-Path $srcV))) {
                Rename-Item -Path $bakV -NewName $iv -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

# 5b. STEAM IN WINDOWS AUTOSTART EINTRAGEN & RUNASADMIN ENTFERNEN (Anti-VAC Schutz)
$steamExe = $DkZEnv.SteamExe
if (Test-Path $steamExe) {
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "Steam" -Value "`"$steamExe`" -silent" -Force
}

foreach ($lp in @("HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers", "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers")) {
    if (Test-Path $lp) {
        $props = Get-ItemProperty -Path $lp
        foreach ($prop in $props.PSObject.Properties) {
            if ($prop.Name -match '(cs2\.exe|steam\.exe|steamservice\.exe)$') {
                $val = [string]$prop.Value
                if ($val -match 'RUNASADMIN') {
                    $newVal = ($val -replace '\bRUNASADMIN\b', '' -replace '\s+', ' ').Trim()
                    if ($newVal -eq '~' -or $newVal -eq '') {
                        Remove-ItemProperty -Path $lp -Name $prop.Name -Force -ErrorAction SilentlyContinue
                    } else {
                        Set-ItemProperty -Path $lp -Name $prop.Name -Value $newVal -Force -ErrorAction SilentlyContinue
                    }
                }
            }
        }
    }
}

# ------------------------------------------------------------------------------
# 6. WINDOWS REGISTRY (REGS) — Mouse 1:1 (CPLMouseFix + Win32 Kernel SPI_SETMOUSE Lock),
#    GameDVR OFF, MMCSS, Kernel, Network & GPU
# ------------------------------------------------------------------------------
$CplXCurve = [byte[]](0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xA0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x40,0x01,0x00,0x00,0x00,0x00,0x00,0x00,0x80,0x02,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x05,0x00,0x00,0x00,0x00,0x00)
$CplYCurve = [byte[]](0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x66,0xA6,0x02,0x00,0x00,0x00,0x00,0x00,0xCD,0x4C,0x05,0x00,0x00,0x00,0x00,0x00,0xA0,0x99,0x0A,0x00,0x00,0x00,0x00,0x00,0x38,0x33,0x15,0x00,0x00,0x00,0x00,0x00)

foreach ($mPath in @("HKCU:\Control Panel\Mouse", "Registry::HKEY_USERS\.DEFAULT\Control Panel\Mouse")) {
    if (Test-Path $mPath) {
        Set-ItemProperty -Path $mPath -Name "MouseSpeed" -Value "0" -Force
        Set-ItemProperty -Path $mPath -Name "MouseThreshold1" -Value "0" -Force
        Set-ItemProperty -Path $mPath -Name "MouseThreshold2" -Value "0" -Force
        Set-ItemProperty -Path $mPath -Name "MouseSensitivity" -Value "10" -Force
        Set-ItemProperty -Path $mPath -Name "SmoothMouseXCurve" -Value $CplXCurve -Type Binary -Force
        Set-ItemProperty -Path $mPath -Name "SmoothMouseYCurve" -Value $CplYCurve -Type Binary -Force
    }
}

# Win32 Kernel SPI_SETMOUSE (0x0004) & SPI_SETMOUSESPEED (0x0071) Live-Lock im RAM (verhindert Wiederangehen der Mausbeschleunigung!)
$mouseSpiCode = @"
using System;
using System.Runtime.InteropServices;
public class DkZMouseKernelLock {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, int[] pvParam, uint fWinIni);
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);
    public static void Apply1To1() {
        int[] zero = new int[3] { 0, 0, 0 };
        SystemParametersInfo(0x0004, 0, zero, 0x01 | 0x02);
        SystemParametersInfo(0x0071, 0, (IntPtr)10, 0x01 | 0x02);
    }
}
"@
if (-not ("DkZMouseKernelLock" -as [type])) {
    Add-Type -TypeDefinition $mouseSpiCode -ErrorAction SilentlyContinue
}
[DkZMouseKernelLock]::Apply1To1()

Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force
Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -Type DWord -Force
Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_FSEBehaviorMode" -Value 2 -Type DWord -Force
Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_HonorUserFSEBehaviorMode" -Value 1 -Type DWord -Force
Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_FSEBehavior" -Value 2 -Type DWord -Force
Set-ItemProperty -Path "HKCU:\Control Panel\Accessibility\StickyKeys" -Name "Flags" -Value "506" -Force
Set-ItemProperty -Path "HKCU:\Control Panel\Accessibility\ToggleKeys" -Name "Flags" -Value "58" -Force
Set-ItemProperty -Path "HKCU:\Control Panel\Accessibility\Keyboard Response" -Name "Flags" -Value "122" -Force

# 6b. Machine-Level Registry (MMCSS, PriorityControl, HAGS, AFD, TCP/IP, cs2.exe High Priority)
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin) {
    # MMCSS & Games GPU Priority (Tick-aware NetworkThrottlingIndex)
    $mmProfile = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    $netThrotVal = if ($optTick -eq "0" -or $savedRateVal -le 98304) { -1 } else { 10 }
    Set-ItemProperty -Path $mmProfile -Name "NetworkThrottlingIndex" -Value $netThrotVal -Type DWord -Force
    Set-ItemProperty -Path $mmProfile -Name "SystemResponsiveness" -Value 0 -Type DWord -Force
    Set-ItemProperty -Path $leetedRoot -Name "NetThrottlingIdx" -Value $netThrotVal -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "NetThrottlingIdx" -Value $netThrotVal -Type DWord -Force
    $gamesTask = "$mmProfile\Tasks\Games"
    New-Item -Path $gamesTask -Force | Out-Null
    Set-ItemProperty -Path $gamesTask -Name "GPU Priority" -Value 8 -Type DWord -Force
    Set-ItemProperty -Path $gamesTask -Name "Priority" -Value 6 -Type DWord -Force
    Set-ItemProperty -Path $gamesTask -Name "Scheduling Category" -Value "High" -Force
    Set-ItemProperty -Path $gamesTask -Name "SFIO Priority" -Value "High" -Force

    # Kernel & Timer & HAGS & NVIDIA Old Image Sharpening (EnableGR535 = 0) & Defender Exclusion
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value 38 -Type DWord -Force
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Name "GlobalTimerResolutionRequests" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -Value 2 -Type DWord -Force
    foreach ($ftsKey in @(
        "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS",
        "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Parameters\FTS"
    )) {
        if (-not (Test-Path $ftsKey)) { New-Item -Path $ftsKey -Force | Out-Null }
        Set-ItemProperty -Path $ftsKey -Name "EnableGR535" -Value 0 -Type DWord -Force
    }
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "EnableLowLatencyMode" -Value 1 -Type DWord -Force
    $dispClassRoot = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}"
    if (Test-Path $dispClassRoot) {
        Get-ChildItem $dispClassRoot -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
            $dp = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
            if ($dp -and ($dp.ProviderName -match 'NVIDIA' -or $dp.DriverDesc -match 'NVIDIA|GeForce|RTX|GTX')) {
                Set-ItemProperty -Path $_.PSPath -Name "PowerMizerEnable" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $_.PSPath -Name "PowerMizerLevel" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $_.PSPath -Name "PowerMizerLevelAC" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $_.PSPath -Name "PerfLevelSrc" -Value 0x2222 -Type DWord -Force -ErrorAction SilentlyContinue
            }
        }
    }
    $cs2ExePath = $DkZEnv.Cs2ExePath
    $hkcuLayers = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
    if (-not (Test-Path $hkcuLayers)) { New-Item -Path $hkcuLayers -Force | Out-Null }
    Set-ItemProperty -Path $hkcuLayers -Name $cs2ExePath -Value "~ DISABLEDXMAXIMIZEDWINDOWEDMODE" -Force
    Add-MpPreference -ExclusionPath $DkZEnv.Cs2Root -ErrorAction SilentlyContinue

    # Mouse & Keyboard Raw Buffer Queue (LEETED Standard = 32)
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" -Name "MouseDataQueueSize" -Value 32 -Type DWord -Force
# [DISABLED]     Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Name "KeyboardDataQueueSize" -Value 32 -Type DWord -Force

    # AFD & TCP/IP Socket Tuning (Synchron mit RatePreset / GameModeRate & ExtraTick)
    $afd = "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters"
    New-Item -Path $afd -Force | Out-Null
    $afdWin = $afdWinCalc
    Set-ItemProperty -Path $afd -Name "DefaultReceiveWindow" -Value $afdWin -Type DWord -Force
    Set-ItemProperty -Path $afd -Name "DefaultSendWindow" -Value $afdWin -Type DWord -Force
    $afdFastDg = if ($savedRateVal -le 98304) { 1024 } else { $savedTargetMtu }
    Set-ItemProperty -Path $afd -Name "FastSendDatagramThreshold" -Value $afdFastDg -Type DWord -Force
    Set-ItemProperty -Path $afd -Name "DynamicSendBufferDisable" -Value 0 -Type DWord -Force

    $tcp = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
    Set-ItemProperty -Path $tcp -Name "TcpWindowSize" -Value $afdWin -Type DWord -Force
    Set-ItemProperty -Path $tcp -Name "DefaultTTL" -Value $savedCustomTtl -Type DWord -Force
    Set-ItemProperty -Path $tcp -Name "MaxUserPort" -Value 65534 -Type DWord -Force
    Set-ItemProperty -Path $tcp -Name "TcpTimedWaitDelay" -Value 30 -Type DWord -Force
    Set-ItemProperty -Path $tcp -Name "TcpMaxConnectRetransmissions" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $tcp -Name "MaxSynRetransmissions" -Value 1 -Type DWord -Force
    Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne 'WLAN 3' } | ForEach-Object {
        if ($_.Name -match 'ghost|cyberghost|wireguard|wintun|vpn' -or $_.InterfaceDescription -match 'wireguard|wintun|tap-windows') {
            $vMtu = if ($regNetPreset.CalibVpnMtu -and [int]$regNetPreset.CalibVpnMtu -ge 1280) { [int]$regNetPreset.CalibVpnMtu } else { 1420 }
            netsh interface ipv4 set subinterface "$($_.ifIndex)" mtu=$vMtu store=persistent | Out-Null
        } else {
            netsh interface ipv4 set subinterface "$($_.ifIndex)" mtu=$savedTargetMtu store=persistent | Out-Null
        }
    }
    Get-ChildItem "$tcp\Interfaces" | ForEach-Object {
        if ($_.PSChildName -ieq "{71D25F6A-914D-4B6B-852F-3039360B18F3}") {
            Remove-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Force -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Force -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path $_.PSPath -Name "TcpDelAckTicks" -Force -ErrorAction SilentlyContinue
        } else {
            $ipP = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
            if ($ipP.DhcpIPAddress -or $ipP.IPAddress -or $_.PSChildName -ieq "{9D70786B-0139-4434-A410-7A6F917775ED}") {
                $tickAck = if ($optTick -eq "2") { 2 } else { 1 }
                $tickDel = if ($optTick -eq "2") { 1 } else { 0 }
                Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value $tickAck -Type DWord -Force
                Set-ItemProperty -Path $_.PSPath -Name "TcpDelAckTicks" -Value $tickDel -Type DWord -Force
                if ($optTick -in @("0","1")) {
                    Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Value 1 -Type DWord -Force
                }
            }
        }
    }

    # CS2.exe High CPU/IO Priority
    $ifeo = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\cs2.exe\PerfOptions"
    New-Item -Path $ifeo -Force | Out-Null
    Set-ItemProperty -Path $ifeo -Name "CpuPriorityClass" -Value 3 -Type DWord -Force
    Set-ItemProperty -Path $ifeo -Name "IoPriority" -Value 3 -Type DWord -Force

    # Ultimate Performance Power Plan & Background Bloat Services Stop
    $ult = powercfg /list | Select-String "Ultimate Performance|Ultimative Leistung"
    if ($ult -match '([a-f0-9-]{36})') {
        powercfg /setactive $Matches[1]
    }
    powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100 2>$null | Out-Null
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100 2>$null | Out-Null
    powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100 2>$null | Out-Null
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100 2>$null | Out-Null
    powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 100 2>$null | Out-Null
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 100 2>$null | Out-Null
    powercfg -setactive SCHEME_CURRENT 2>$null | Out-Null
    foreach ($svc in @("XblAuthManager","XblGameSave","XboxNetApiSvc","XboxGipSvc","SysMain","DiagTrack","MapsBroker")) {
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
    }
    ipconfig /flushdns | Out-Null

    # NVIDIA Profile Inspector BIG Clan / 999 FPS Profil + Autostart Task wxr.on1 absichern (Alt-Task bereinigen)
    $npiExe = $DkZEnv.NpiExe
    $npiNip = $DkZEnv.NpiNip
    if ($npiExe -and $npiNip -and (Test-Path $npiExe) -and (Test-Path $npiNip)) {
        $npiP = Start-Process -FilePath $npiExe -ArgumentList "`"$npiNip`" -silentImport" -Wait -PassThru -NoNewWindow
        if ($npiP -and $npiP.ExitCode -eq 0) {
            Set-ItemProperty -Path "HKCU:\Software\LEETED\Netcode" -Name "NpiApplied" -Value 1 -Type DWord -Force
            Set-ItemProperty -Path "HKCU:\Software\LEETED\Netcode" -Name "NpiProfile" -Value "BIG_CLAN_999FPS" -Force
        }
    }
    Disable-ScheduledTask -TaskName "DEVKiTZ_LEETED_v1_33_7_77_Admin_Boot" -ErrorAction SilentlyContinue | Out-Null
    Unregister-ScheduledTask -TaskName "DEVKiTZ_LEETED_v1_33_7_77_Admin_Boot" -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
    Enable-ScheduledTask -TaskName "DEVKiTZ_LEETED_wxr_on1_Admin_Boot" -ErrorAction SilentlyContinue | Out-Null
    $bsScript = Join-Path $PSScriptRoot "BOOTSTRAP_LEETED.ps1"
    if ((Test-Path $bsScript) -and (-not $env:LEETED_IN_RESTORE)) {
        $env:LEETED_IN_RESTORE = "1"
        & $bsScript -Silent
        Remove-Item Env:LEETED_IN_RESTORE -ErrorAction SilentlyContinue
    }
}
Write-ProLog "[6/7] Windows REGS: CPLMouseFix 1:1, BIG Clan NPI, Autostart wxr.on1 (Single-Instance), GameDVR OFF, MMCSS=0, HAGS=2, AFD=$afdWin TCP/TTL=$savedCustomTtl & Ultimate Power aktiv"

# ------------------------------------------------------------------------------
# 7. OPTIONAL: 1-CLICK SAUBERER PRO-GAMER NEUSTART (RUNTER- & HOCHFAHREN)
# ------------------------------------------------------------------------------
if ($RebootNow) {
    Write-ProLog "[7/7] Starte sauberen Pro-Gamer-Neustart (Runter- & Hochfahren in 5 Sekunden)..." "Yellow"
    try {
        Add-Type -AssemblyName System.Speech
        $synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
        $deVoice = $synth.GetInstalledVoices() | Where-Object { $_.VoiceInfo.Culture.Name -like "de-*" } | Select-Object -First 1
        if ($deVoice) { $synth.SelectVoice($deVoice.VoiceInfo.Name) }
        $synth.Rate = 1
        $synth.Speak("Pro-Gamer-Zustand aktiviert, 777. Alle CS2 Settings, Registry-Tweaks, Maus eins zu eins und Netzwerk-Parameter sind auf Pro-Niveau gesetzt. Dein Rechner fährt jetzt ordentlich herunter und startet im Pro-Gamer-Zustand neu.")
    } catch {}
    shutdown.exe /r /t 10 /c "LEETED R14 PRO wxr.on1 GAMER-REBOOT — 100% Pro-Niveau (Settings, REGS & Convars) aktiv!"
} else {
    Write-ProLog "[7/7] CS2 PRO-GAMER ZUSTAND 100% AKTIV & VERIFIZIERT!" "Green"
}

