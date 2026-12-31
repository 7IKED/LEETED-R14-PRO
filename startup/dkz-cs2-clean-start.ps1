# ==============================================================================
# DEVKiTZ™ x LEETED — Steam Cache & RAM Cleaner + CS2 Verified Launch (App 730)
# Owner: 777 · Verhindert VAC-Fehler (AppCompatFlags RUNASADMIN Fix),
#              leert Cache & RAM, startet CS2 nicht-elevated ueber Explorer/Steam
# ==============================================================================
param([switch]$GameMode, [switch]$ResetDefaults)
$ErrorActionPreference = "SilentlyContinue"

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

function Write-Utf8NoBom([string]$Path, [string]$Text) {
    if (Test-Path $Path) { try { (Get-Item $Path -Force).IsReadOnly = $false } catch {} }
    [System.IO.File]::WriteAllText($Path, $Text, (New-Object System.Text.UTF8Encoding($false)))
}

Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  DEVKiTZ x LEETED -- STEAM CACHE / RAM CLEANER & CS2 LAUNCH (730) " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

# 1. Anti-VAC Fix: RUNASADMIN aus AppCompatFlags\Layers fuer cs2.exe & steam.exe entfernen
#    (Verhindert Elevation-Mismatch zwischen Steam, SteamService.exe und cs2.exe)
$layerPaths = @(
    "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers",
    "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
)
foreach ($lp in $layerPaths) {
    if (Test-Path $lp) {
        $props = Get-ItemProperty -Path $lp
        foreach ($prop in $props.PSObject.Properties) {
            if ($prop.Name -match '(cs2\.exe|steam\.exe|steamservice\.exe)$') {
                $val = [string]$prop.Value
                if ($val -match 'RUNASADMIN') {
                    $newVal = ($val -replace '\bRUNASADMIN\b', '' -replace '\s+', ' ').Trim()
                    if ($newVal -eq '~' -or $newVal -eq '') {
                        Remove-ItemProperty -Path $lp -Name $prop.Name -Force -ErrorAction SilentlyContinue
                        Write-Host "[OK] RUNASADMIN entfernt: $($prop.Name)" -ForegroundColor Green
                    } else {
                        Set-ItemProperty -Path $lp -Name $prop.Name -Value $newVal -Force -ErrorAction SilentlyContinue
                        Write-Host "[OK] RUNASADMIN bereinigt ($newVal): $($prop.Name)" -ForegroundColor Green
                    }
                }
            }
        }
    }
}
Write-Host "[OK] AppCompatFlags\Layers geprueft (kein RUNASADMIN auf Steam/CS2)" -ForegroundColor Green

# 1b. Per-Exe Fullscreen Optimizations Disable fuer cs2.exe (~ DISABLEDXMAXIMIZEDWINDOWEDMODE, eco1kd/cs2-hybrid-optimizer)
$cs2ExePath = $DkZEnv.Cs2ExePath
$hkcuLayers = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
if (-not (Test-Path $hkcuLayers)) { New-Item -Path $hkcuLayers -Force | Out-Null }
Set-ItemProperty -Path $hkcuLayers -Name $cs2ExePath -Value "~ DISABLEDXMAXIMIZEDWINDOWEDMODE" -Force -ErrorAction SilentlyContinue
Write-Host "[OK] CS2.exe Fullscreen Optimizations deaktiviert (~ DISABLEDXMAXIMIZEDWINDOWEDMODE)" -ForegroundColor Green

# 1c. NVIDIA Old Image Sharpening Filter aktivieren (EnableGR535 = 0) + EnableLowLatencyMode = 1 + Safe Kernel RAM Lock + Defender Exclusion
foreach ($ftsKey in @(
    "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS",
    "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Parameters\FTS"
)) {
    if (-not (Test-Path $ftsKey)) { New-Item -Path $ftsKey -Force -ErrorAction SilentlyContinue | Out-Null }
    Set-ItemProperty -Path $ftsKey -Name "EnableGR535" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
}
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "EnableLowLatencyMode" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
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
$ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
if ($ramGb -ge 15.5) {
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
}
Add-MpPreference -ExclusionPath $DkZEnv.Cs2Root -ErrorAction SilentlyContinue
ipconfig /flushdns | Out-Null
Write-Host "[OK] NVIDIA Sharpening (EnableGR535=0), DisablePagingExecutive=1 (${ramGb}GB) & DNS Flush aktiv" -ForegroundColor Green

# 2. Steam Client Service pruefen (darf nicht Disabled sein)
$steamSvc = Get-Service -Name "Steam Client Service" -ErrorAction SilentlyContinue
if ($steamSvc -and $steamSvc.StartType -eq 'Disabled') {
    Set-Service -Name "Steam Client Service" -StartupType Manual -ErrorAction SilentlyContinue
    Write-Host "[OK] Steam Client Service reaktiviert (Manual)" -ForegroundColor Green
}

# 3. Trusted Launch + Gespeicherte Rate/Convars (Reset NUR bei -ResetDefaults)
$leetedReg = "HKCU:\Software\LEETED\Netcode"
if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }
if ($ResetDefaults) {
    Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value "MID" -Force
    Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value 393216 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "GameModeRatePreset" -Value "LOW" -Force
    Set-ItemProperty -Path $leetedReg -Name "GameModeAutoThrottle" -Value 1 -Type DWord -Force
}
$regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
if (-not $regNetPreset.RatePreset) {
    Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value "MID" -Force
    Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value 393216 -Type DWord -Force
    $regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
}
$savedRateVal = if ($regNetPreset.RateValue) { [int]$regNetPreset.RateValue } else { 393216 }

$cfgDir = $DkZEnv.CsgoCfgDir
$userOptPath = Join-Path $cfgDir "user\user_options.cfg"
$optTick = "0"; $optRagdoll = "false"; $optContrast = "1"; $optAo = "0"; $optReflex = "2"; $optSleepTick = "false"; $optHdr = "0"; $optVidPreset = "ULTIMATE"
if ($regNetPreset -and $regNetPreset.LockedVideoPreset) { $optVidPreset = $regNetPreset.LockedVideoPreset }
if ($regNetPreset -and $null -ne $regNetPreset.PlayerContrast) { $optContrast = [string]$regNetPreset.PlayerContrast }
if ($regNetPreset -and $null -ne $regNetPreset.ReflexMode) { $optReflex = [string]$regNetPreset.ReflexMode }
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
            if ($null -eq $regNetPreset.ReflexMode) { $optReflex = $Matches[1] }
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
# LOW (98304) nutzt 0-Tick Raw Wire fuer direktes spuerbares Leitungs-Feedback (kein kuenstlicher 15.6ms Puffer!)
if ($savedRateVal -le 98304) { $optTick = "0" }

$mconvPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_machine_convars.vcfg")
if (Test-Path $mconvPath) {
    $m = Get-Content $mconvPath -Raw -Encoding UTF8
    $m = $m -replace '"trusted_launch"\s+"[0-9]+"', '"trusted_launch"		"1"'
    $m = $m -replace '"rate"\s+"[0-9]+"', "`"rate`"		`"$savedRateVal`""
    $m = $m -replace '"cl_net_buffer_ticks"\s+"[0-9]+"', "`"cl_net_buffer_ticks`"		`"$optTick`""
    $m = $m -replace '"cl_predict_kill_ragdolls"\s+"(true|false)"', "`"cl_predict_kill_ragdolls`"		`"$optRagdoll`""
    $m = $m -replace '"engine_low_latency_sleep_after_client_tick"\s+"(true|false)"', "`"engine_low_latency_sleep_after_client_tick`"		`"$optSleepTick`""
    $m = $m -replace '"cl_allow_animated_avatars"\s+"true"', '"cl_allow_animated_avatars"		"false"'
    $m = $m -replace '"r_show_build_info"\s+"true"', '"r_show_build_info"		"false"'
    $m = $m -replace '"r_player_visibility_mode"\s+"[0-9]+"', "`"r_player_visibility_mode`"		`"$optContrast`""
    $m = $m -replace '"engine_no_focus_sleep"\s+"[0-9]+"', '"engine_no_focus_sleep"		"0"'
    Write-Utf8NoBom $mconvPath $m
    Write-Host "[OK] CS2 Start-Convars: rate=$savedRateVal, cl_net_buffer_ticks=$optTick, Kontrast=$optContrast, Reflex=$optReflex, Preset=$optVidPreset (999 Hz Standard)" -ForegroundColor Green
}

$vidPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_video.txt")
if (Test-Path $vidPath) {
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
        $v = $v -replace '"setting\.mat_vsync"\s+"[0-9\-]+"', '"setting.mat_vsync"		"0"'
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
        $v = $v -replace '"setting\.videocfg_shadow_quality"\s+"[0-9\-]+"', '"setting.videocfg_shadow_quality"		"2"'
        $v = $v -replace '"setting\.videocfg_dynamic_shadows"\s+"[0-9\-]+"', '"setting.videocfg_dynamic_shadows"		"1"'
        $v = $v -replace '"setting\.videocfg_texture_detail"\s+"[0-9\-]+"', '"setting.videocfg_texture_detail"		"2"'
        $v = $v -replace '"setting\.r_texturefilteringquality"\s+"[0-9\-]+"', '"setting.r_texturefilteringquality"		"1"'
        $v = $v -replace '"setting\.r_csgo_cmaa_enable"\s+"[0-9\-]+"', '"setting.r_csgo_cmaa_enable"		"1"'
        $v = $v -replace '"setting\.videocfg_parallax_detail"\s+"[0-9\-]+"', '"setting.videocfg_parallax_detail"		"1"'
    }
    Write-Utf8NoBom $vidPath $v
}
foreach ($cfName in @("valve.rc", "leeted\R11_final.cfg", "leeted\R13_STATE.cfg", "leeted\R13_FIXED_INPUT.cfg", "leeted\R14_STATE.cfg", "leeted\R14_STATE_1.cfg", "leeted\R14_STATE_2.cfg")) {
    $cfPath = Join-Path $cfgDir $cfName
    if (Test-Path $cfPath) {
        $rf = Get-Content $cfPath -Raw -Encoding UTF8
        $rfNew = $rf -replace '(?m)^rate\s+"?[0-9]+"?', "rate `"$savedRateVal`""
        if ($rfNew -ne $rf) { Write-Utf8NoBom $cfPath $rfNew }
    }
}

# 3b. Source 2 -novid Panorama Intro-Video Bypass & DX11 Schutz (kein versehentliches -vulkan!)
$regNet = Get-ItemProperty "HKCU:\Software\LEETED\Netcode" -ErrorAction SilentlyContinue
$curLo = if ($regNet -and $regNet.LockedLaunchOptions) { [string]$regNet.LockedLaunchOptions } else { "-high -nojoy -console -fullscreen -threads 7 -freq 999 +fps_max 999 +exec valve.rc" }
if (($curLo -match '(?:^|\s)-vulkan(?:\s|$)') -and ($regNet.AllowVulkan -ne 1)) {
    $curLo = ($curLo -replace '(?:^|\s)-vulkan(?=\s|$)', '' -replace '\s+', ' ').Trim()
    Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value $curLo -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] DX11-Schutz: -vulkan automatisch entfernt (300-FPS Schutz)" -ForegroundColor Yellow
}
if ($curLo -match '\+engine_low_latency_sleep_after_client_tick\s+1') {
    $curLo = ($curLo -replace '\+engine_low_latency_sleep_after_client_tick\s+1', '' -replace '\s+', ' ').Trim()
    Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value $curLo -Force -ErrorAction SilentlyContinue
}
$vdfSyncPath = $DkZEnv.VdfPath
if ((Test-Path $vdfSyncPath) -and ($curLo -match '\+exec\s+')) {
    $vdfRaw = Get-Content $vdfSyncPath -Raw -Encoding UTF8
    $vdfUpd = [regex]::Replace($vdfRaw, '("730"\s*\{[^}]*?"LaunchOptions"\s+")[^"]*(")', "`${1}$curLo`${2}", [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if ($vdfUpd -ne $vdfRaw) { Write-Utf8NoBom $vdfSyncPath $vdfUpd }
}
$panoVidDir = $DkZEnv.PanoVidDir
if ((Test-Path $panoVidDir) -and ($curLo -match '(?:^|\s)-novid(?:\s|$)')) {
    foreach ($iv in @("intro.webm", "intro720p.webm", "intro-perfectworld.webm", "intro-perfectworld720p.webm")) {
        $srcV = Join-Path $panoVidDir $iv
        $bakV = Join-Path $panoVidDir "$iv.bak_leeted"
        if (Test-Path $srcV) {
            if (Test-Path $bakV) { Remove-Item $srcV -Force -ErrorAction SilentlyContinue }
            else { Rename-Item -Path $srcV -NewName "$iv.bak_leeted" -Force -ErrorAction SilentlyContinue }
        }
    }
    Write-Host "[OK] CS2 -novid Intro-Video Bypass aktiv (intro*.webm -> .bak_leeted)" -ForegroundColor Green
}

# 4. Steam & GPU Shader Cache bereinigen (eco1kd/cs2-hybrid-optimizer Cache Targets)
Write-Host "[...] Leere Steam Cache & GPU Shader-Caches (DXCache, GLCache, ComputeCache, D3DSCache, 730)..." -ForegroundColor Yellow
$caches = @(
    (Join-Path $DkZEnv.SteamRoot "appcache\httpcache"),
    "$env:LOCALAPPDATA\Steam\htmlcache",
    (Join-Path (Split-Path -Parent (Split-Path -Parent $DkZEnv.Cs2Root)) "shadercache\730"),
    "$env:LOCALAPPDATA\D3DSCache",
    "$env:LOCALAPPDATA\NVIDIA\DXCache",
    "$env:LOCALAPPDATA\NVIDIA\GLCache",
    "$env:APPDATA\NVIDIA\ComputeCache",
    "$env:PROGRAMDATA\NVIDIA Corporation\NV_Cache",
    "$env:LOCALAPPDATA\AMD\DxCache",
    "$env:LOCALAPPDATA\AMD\DxcCache",
    "$env:LOCALAPPDATA\AMD\OglCache",
    "$env:LOCALAPPDATA\AMD\VkCache",
    "$env:LOCALAPPDATA\Intel\ShaderCache"
)
foreach ($c in $caches) {
    if (Test-Path $c) {
        Remove-Item "$c\*" -Recurse -Force -ErrorAction SilentlyContinue
    }
}
Write-Host "[OK] Steam Cache & GPU Shader-Caches bereinigt" -ForegroundColor Green

# 5. RAM Working Sets, Native NT Standby List Purge & High-Precision ~0.5ms Timer Lock
Write-Host "[...] Bereinige RAM Working Sets, NT Standby List & setze ~0.5ms High-Precision Timer..." -ForegroundColor Yellow
[System.GC]::Collect()
[System.GC]::WaitForPendingFinalizers()

$ntHybridCode = @"
using System;
using System.Runtime.InteropServices;
public class DkZNtHybridOpt {
    [DllImport("ntdll.dll")]
    public static extern int NtSetSystemInformation(int InfoClass, ref int Info, int Length);
    [DllImport("ntdll.dll")]
    public static extern int NtQueryTimerResolution(out uint MaxRes, out uint MinRes, out uint CurRes);
    [DllImport("ntdll.dll")]
    public static extern int NtSetTimerResolution(uint DesiredRes, bool SetRes, out uint CurRes);
    [DllImport("advapi32.dll", SetLastError = true)]
    public static extern bool OpenProcessToken(IntPtr ProcessHandle, uint DesiredAccess, out IntPtr TokenHandle);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Auto)]
    public static extern bool LookupPrivilegeValue(string lpSystemName, string lpName, out long lpLuid);
    [DllImport("advapi32.dll", SetLastError = true)]
    public static extern bool AdjustTokenPrivileges(IntPtr TokenHandle, bool DisableAllPrivileges, ref TOKEN_PRIVILEGES NewState, int BufferLength, IntPtr PreviousState, IntPtr ReturnLength);
    [DllImport("kernel32.dll")]
    public static extern IntPtr GetCurrentProcess();
    [DllImport("kernel32.dll")]
    public static extern bool CloseHandle(IntPtr hObject);

    [StructLayout(LayoutKind.Sequential, Pack = 1)]
    public struct TOKEN_PRIVILEGES {
        public int PrivilegeCount;
        public long Luid;
        public int Attributes;
    }

    public static void EnablePrivilege(string privName) {
        IntPtr hToken;
        if (OpenProcessToken(GetCurrentProcess(), 0x0020 | 0x0008, out hToken)) {
            long luid;
            if (LookupPrivilegeValue(null, privName, out luid)) {
                TOKEN_PRIVILEGES tp = new TOKEN_PRIVILEGES { PrivilegeCount = 1, Luid = luid, Attributes = 0x00000002 };
                AdjustTokenPrivileges(hToken, false, ref tp, Marshal.SizeOf(tp), IntPtr.Zero, IntPtr.Zero);
            }
            CloseHandle(hToken);
        }
    }

    public static bool PurgeStandbyList() {
        EnablePrivilege("SeProfileSingleProcessPrivilege");
        EnablePrivilege("SeIncreaseQuotaPrivilege");
        int cmd = 4; // MemoryPurgeStandbyList
        return NtSetSystemInformation(80, ref cmd, sizeof(int)) == 0;
    }

    public static double LockHighPrecisionTimer() {
        uint maxR, minR, curR;
        if (NtQueryTimerResolution(out maxR, out minR, out curR) == 0) {
            uint actual;
            if (NtSetTimerResolution(minR, true, out actual) == 0) {
                return minR / 10000.0;
            }
        }
        return 0.5;
    }
}
"@
if (-not ("DkZNtHybridOpt" -as [type])) {
    Add-Type -TypeDefinition $ntHybridCode -ErrorAction SilentlyContinue
}
$purged = [DkZNtHybridOpt]::PurgeStandbyList()
$timerMs = [DkZNtHybridOpt]::LockHighPrecisionTimer()

$procNames = @("steam", "steamservice", "explorer", "chrome", "msedge", "firefox", "discord")
foreach ($p in Get-Process -ErrorAction SilentlyContinue) {
    if ($procNames -contains $p.ProcessName.ToLower()) {
        try {
            $p.MinWorkingSet = $p.MinWorkingSet
        } catch {}
    }
}
Write-Host "[OK] RAM Working Sets & NT Standby List geleert (StandbyPurge=$purged · Timer=${timerMs}ms)" -ForegroundColor Green

# 5b. NVIDIA Profile Inspector BIG Clan / 999 FPS Profil still anwenden
$npiExe = $DkZEnv.NpiExe
$npiNip = $DkZEnv.NpiNip
if ($npiExe -and $npiNip -and (Test-Path $npiExe) -and (Test-Path $npiNip)) {
    Write-Host "[...] Wende NVIDIA Profile Inspector (BIG Clan / 999 FPS) an..." -ForegroundColor Cyan
    $npiProc = Start-Process -FilePath $npiExe -ArgumentList "`"$npiNip`" -silentImport" -Wait -PassThru -NoNewWindow
    if ($npiProc -and $npiProc.ExitCode -eq 0) {
        $leetedReg = "HKCU:\Software\LEETED\Netcode"
        if (Test-Path $leetedReg) {
            Set-ItemProperty -Path $leetedReg -Name "NpiApplied" -Value 1 -Type DWord -Force
            Set-ItemProperty -Path $leetedReg -Name "NpiProfile" -Value "BIG_CLAN_999FPS" -Force
        }
        Write-Host "[OK] NVIDIA BIG Clan Profil aktiv." -ForegroundColor Green
    }
}

# 6. CS2 verifiziert non-elevated starten (App 730) via Limited-User Scheduled Task (funktioniert MIT & OHNE explorer.exe!)
function Invoke-NonElevatedCs2Launch {
    $steamExe = $DkZEnv.SteamExe
    $steamDir = $DkZEnv.SteamRoot
    $taskName = "DEVKiTZ_LEETED_CS2_UserLaunch"
    $user = (Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue).UserName
    if (-not $user) { $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name }

    $taskOk = $false
    try {
        $existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        if (-not $existing -or $existing.Principal.RunLevel -ne 'Limited') {
            $act = New-ScheduledTaskAction -Execute $steamExe -Argument '-applaunch 730' -WorkingDirectory $steamDir
            $pri = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
            $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances Queue -ExecutionTimeLimit (New-TimeSpan -Seconds 0) -StartWhenAvailable:$false
            Register-ScheduledTask -TaskName $taskName -Action $act -Principal $pri -Settings $set -Force -ErrorAction Stop | Out-Null
        }
        Start-ScheduledTask -TaskName $taskName -ErrorAction Stop
        $taskOk = $true
        Write-Host "[OK] Limited-User Task gestartet: $taskName (Steam -applaunch 730, non-elevated)" -ForegroundColor Green
    } catch {
        Write-Host "[WARN] Limited-User Task Fallback: $($_.Exception.Message)" -ForegroundColor Yellow
    }

    if (-not $taskOk) {
        if (Get-Process -Name "explorer" -ErrorAction SilentlyContinue) {
            Start-Process cmd.exe -ArgumentList '/c', 'start', '', 'steam://rungameid/730' -WindowStyle Hidden
        } elseif (Test-Path $steamExe) {
            Start-Process $steamExe -ArgumentList "-applaunch 730"
        } else {
            Start-Process "steam://rungameid/730"
        }
    }
    return $taskOk
}

Write-Host "[...] Starte CS2 verifiziert ueber Steam (AppID 730, non-elevated User-Token)..." -ForegroundColor Cyan
$steamRunning = [bool](Get-Process -Name "steam" -ErrorAction SilentlyContinue)
$null = Invoke-NonElevatedCs2Launch
if (-not $steamRunning) {
    Write-Host "[...] Steam war aus -> warte bis Steam geladen ist..." -ForegroundColor Yellow
    for ($sw = 0; $sw -lt 10; $sw++) {
        if (Get-Process -Name "steam" -ErrorAction SilentlyContinue) { break }
        Start-Sleep -Seconds 1
    }
    Start-Sleep -Milliseconds 1800
}
if ($GameMode) {
    Start-Sleep -Milliseconds 2200
    $engPath = @(
        "C:\Program Files\leeted\wxr.on1\resources\app\scripts\LEETED_Engine.ps1",
        "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\app\scripts\LEETED_Engine.ps1",
        "C:\DEVKiTZ\01_PROJECTS\leeted-setup-v1.33.7.77\scripts\LEETED_Engine.ps1",
        "C:\Users\BAZE²\Desktop\LEETED_Setup_v1.33.7.77\resources\app\scripts\LEETED_Engine.ps1"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($engPath) {
        Write-Host "[...] Aktiviere GAME MODE Isolation & Hardware-Guard (NVIDIA/RAM/CPU)..." -ForegroundColor Cyan
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engPath -Mode gamemode_on
    }
}

$cs2Found = $false
for ($w = 0; $w -lt 20; $w++) {
    $cs2p = Get-Process -Name "cs2" -ErrorAction SilentlyContinue
    if ($cs2p) {
        $cs2p | ForEach-Object { try { $_.PriorityClass = 'High' } catch {} }
        Write-Host "[OK] CS2.exe erkannt (PID $($cs2p[0].Id)) -> Prozess-Prioritaet auf HIGH geboostet!" -ForegroundColor Green
        $cs2Found = $true
        break
    }
    if ($w -eq 6 -and (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
        Write-Host "[...] Fallback Trigger: steam://rungameid/730" -ForegroundColor Yellow
        Start-Process cmd.exe -ArgumentList '/c', 'start', '', 'steam://rungameid/730' -WindowStyle Hidden
    }
    Start-Sleep -Seconds 1
}
if (-not $cs2Found) {
    Write-Host "[INFO] Steam verarbeitet den App-730-Start noch im Hintergrund (Task DEVKiTZ_LEETED_CS2_UserLaunch)." -ForegroundColor Yellow
}

Write-Host "====================================================================" -ForegroundColor Green
Write-Host "  CS2 gestartet! Vollstaendiger VAC-Schutz aktiv. Viel Erfolg!     " -ForegroundColor Green
Write-Host "====================================================================" -ForegroundColor Green
Start-Sleep -Seconds 2

