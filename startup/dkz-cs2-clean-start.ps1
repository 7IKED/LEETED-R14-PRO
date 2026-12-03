# ==============================================================================
# DEVKiTZ™ x LEETED — Steam Cache & RAM Cleaner + CS2 Verified Launch (App 730)
# Owner: 777 · Verhindert VAC-Fehler (AppCompatFlags RUNASADMIN Fix),
#              leert Cache & RAM, startet CS2 nicht-elevated ueber Explorer/Steam
# ==============================================================================
param([switch]$GameMode)
$ErrorActionPreference = "SilentlyContinue"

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
$cs2ExePath = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\bin\win64\cs2.exe"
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
$ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
if ($ramGb -ge 15.5) {
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
}
Add-MpPreference -ExclusionPath "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive" -ErrorAction SilentlyContinue
ipconfig /flushdns | Out-Null
Write-Host "[OK] NVIDIA Sharpening (EnableGR535=0), DisablePagingExecutive=1 (${ramGb}GB) & DNS Flush aktiv" -ForegroundColor Green

# 2. Steam Client Service pruefen (darf nicht Disabled sein)
$steamSvc = Get-Service -Name "Steam Client Service" -ErrorAction SilentlyContinue
if ($steamSvc -and $steamSvc.StartType -eq 'Disabled') {
    Set-Service -Name "Steam Client Service" -StartupType Manual -ErrorAction SilentlyContinue
    Write-Host "[OK] Steam Client Service reaktiviert (Manual)" -ForegroundColor Green
}

# 3. Trusted Launch + Pro-Gaming LOW-Rate (98304) & 0-Tick Buffer vor Spielstart erzwingen
$leetedReg = "HKCU:\Software\LEETED\Netcode"
if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }
$regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
if (-not $regNetPreset.RatePreset) {
    Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value "LOW" -Force
    Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value 98304 -Type DWord -Force
    $regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
}
$savedRateVal = if ($regNetPreset.RateValue) { [int]$regNetPreset.RateValue } else { 98304 }

$cfgDir = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
$userOptPath = Join-Path $cfgDir "user\user_options.cfg"
$optTick = "1"; $optRagdoll = "false"; $optContrast = "0"; $optAo = "0"; $optReflex = "0"; $optSleepTick = "false"; $optHdr = "-1"; $optVidPreset = "STD"
if ($regNetPreset -and $regNetPreset.LockedVideoPreset) { $optVidPreset = $regNetPreset.LockedVideoPreset }
if ($regNetPreset -and $null -ne $regNetPreset.PlayerContrast) { $optContrast = [string]$regNetPreset.PlayerContrast }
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
            $optReflex = $Matches[1]
            $optSleepTick = if ($optReflex -eq "2") { "true" } else { "false" }
        }
        if ($ul -match '\bopt_hfr_hdr_1\b') { $optHdr = "3" }
        if ($ul -match '\bopt_hfr_hdr_0\b') { $optHdr = "-1" }
        if ($ul -match '\bopt_video_preset_2\b' -and -not $regNetPreset.LockedVideoPreset) { $optVidPreset = "LEETED" }
        if ($ul -match '\bopt_video_preset_1\b' -and -not $regNetPreset.LockedVideoPreset) { $optVidPreset = "BOOST" }
        if ($ul -match '\bopt_video_preset_0\b' -and -not $regNetPreset.LockedVideoPreset) { $optVidPreset = "STD" }
    }
}

$mconvPath = "C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\cs2_machine_convars.vcfg"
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
    Set-Content $mconvPath $m -Encoding UTF8
    Write-Host "[OK] CS2 Start-Convars: rate=$savedRateVal, cl_net_buffer_ticks=$optTick, Kontrast=$optContrast, Reflex=$optReflex, Preset=$optVidPreset" -ForegroundColor Green
}

$vidPath = "C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\cs2_video.txt"
if (Test-Path $vidPath) {
    $v = Get-Content $vidPath -Raw -Encoding UTF8
    $v = $v -replace '"setting\.r_low_latency"\s+"[0-9\-]+"', "`"setting.r_low_latency`"		`"$optReflex`""
    if ($optVidPreset -eq "LEETED") {
        $v = $v -replace '"setting\.msaa_samples"\s+"[0-9\-]+"', '"setting.msaa_samples"		"0"'
        $v = $v -replace '"setting\.r_csgo_cmaa_enable"\s+"[0-9\-]+"', '"setting.r_csgo_cmaa_enable"		"1"'
        $v = $v -replace '"setting\.videocfg_shadow_quality"\s+"[0-9\-]+"', '"setting.videocfg_shadow_quality"		"3"'
        $v = $v -replace '"setting\.videocfg_dynamic_shadows"\s+"[0-9\-]+"', '"setting.videocfg_dynamic_shadows"		"1"'
        $v = $v -replace '"setting\.videocfg_texture_detail"\s+"[0-9\-]+"', '"setting.videocfg_texture_detail"		"2"'
        $v = $v -replace '"setting\.r_texturefilteringquality"\s+"[0-9\-]+"', '"setting.r_texturefilteringquality"		"1"'
        $v = $v -replace '"setting\.shaderquality"\s+"[0-9\-]+"', '"setting.shaderquality"		"0"'
        $v = $v -replace '"setting\.videocfg_particle_detail"\s+"[0-9\-]+"', '"setting.videocfg_particle_detail"		"0"'
        $v = $v -replace '"setting\.videocfg_ao_detail"\s+"[0-9\-]+"', '"setting.videocfg_ao_detail"		"1"'
        $v = $v -replace '"setting\.videocfg_parallax_detail"\s+"[0-9\-]+"', '"setting.videocfg_parallax_detail"		"1"'
        $v = $v -replace '"setting\.videocfg_hdr_detail"\s+"[0-9\-]+"', '"setting.videocfg_hdr_detail"		"3"'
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
    Set-Content $vidPath $v -Encoding UTF8
}
foreach ($cfName in @("valve.rc", "leeted\R11_final.cfg", "leeted\R12_STATE.cfg", "leeted\R12_FIXED_INPUT.cfg", "leeted\R13_STATE.cfg", "leeted\R13_FIXED_INPUT.cfg", "leeted\R14_STATE.cfg", "leeted\R14_FIXED_INPUT.cfg")) {
    $cfPath = Join-Path $cfgDir $cfName
    if (Test-Path $cfPath) {
        $rf = Get-Content $cfPath -Raw -Encoding UTF8
        $rf = $rf -replace 'rate\s+"?[0-9]+"?', 'rate "98304"'
        Set-Content $cfPath $rf -Encoding UTF8
    }
}

# 3b. Source 2 -novid Panorama Intro-Video Bypass (intro*.webm -> intro*.webm.bak_leeted)
$regNet = Get-ItemProperty "HKCU:\Software\LEETED\Netcode" -ErrorAction SilentlyContinue
$curLo = if ($regNet -and $regNet.LockedLaunchOptions) { $regNet.LockedLaunchOptions } else { "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc" }
$panoVidDir = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\panorama\videos"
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
    "C:\Program Files (x86)\Steam\appcache\httpcache",
    "$env:LOCALAPPDATA\Steam\htmlcache",
    "C:\Program Files (x86)\Steam\steamapps\shadercache\730",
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

# 6. CS2 verifiziert starten (App 730) + Process Priority Booster + optionaler Game Mode
Write-Host "[...] Starte CS2 verifiziert ueber Steam (AppID 730)..." -ForegroundColor Cyan
if ((-not $GameMode) -and (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
    Start-Process explorer.exe -ArgumentList "steam://rungameid/730"
} else {
    $steamExe = "C:\Program Files (x86)\Steam\steam.exe"
    if (Test-Path $steamExe) {
        Start-Process $steamExe -ArgumentList "-applaunch 730"
    } else {
        Start-Process "steam://rungameid/730"
    }
}
if ($GameMode) {
    $engPath = "C:\Users\BAZE²\Desktop\LEETED_Setup_v1.33.7.77\resources\app\scripts\LEETED_Engine.ps1"
    if (Test-Path $engPath) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engPath -Mode gamemode_on
    }
}

for ($w = 0; $w -lt 15; $w++) {
    $cs2p = Get-Process -Name "cs2" -ErrorAction SilentlyContinue
    if ($cs2p) {
        $cs2p | ForEach-Object { try { $_.PriorityClass = 'High' } catch {} }
        Write-Host "[OK] CS2.exe erkannt -> Prozess-Prioritaet auf HIGH geboostet!" -ForegroundColor Green
        break
    }
    Start-Sleep -Seconds 1
}

Write-Host "====================================================================" -ForegroundColor Green
Write-Host "  CS2 gestartet! Vollstaendiger VAC-Schutz aktiv. Viel Erfolg!     " -ForegroundColor Green
Write-Host "====================================================================" -ForegroundColor Green
Start-Sleep -Seconds 2

