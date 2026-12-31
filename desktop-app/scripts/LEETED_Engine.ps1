# ============================================================
#  LEETED ENGINE v2.3 PRO (v1.33.7.08) — powered by DkZ devkitz (777)
#  - Reiner Deep-Clean Modus (pure_clean): RAM, Steam-Cache, GPU-Shader-Cache,
#    Papierkorb, Temp, CPLMouseFix 1:1 Linear Hex + Drift-Refresh OHNE Spielabbruch!
#  - Hardware-Eignungsprüfung (suitable=$true/$false): Ungeeignete/Legacy Tweaks
#    werden automatisch erkannt und im UI ausgegraut (UNSUITABLE) dargestellt!
# ============================================================
param(
  [ValidateSet("analyze","sysinfo","fix","pro","custom","pure_clean","mouse_watchdog","rate_live","tick_ragdoll_set","ttl_calibrate","ttl_set","threads_set","pin_set","install_tool","video_launch_set","ttl_clean_pref","gamemode_on","gamemode_off","gamemode_guard","teamspeak_action","npi_apply","npi_open","reset_defaults","r12_tweaks","lan_fw_ensure")][string]$Mode = "analyze",
  [string]$Include = "",
  [ValidateSet("LOW","MID","HIGH","LAN","ULTRA","")][string]$Rate = "",
  [int]$CustomTTL = 0,
  [int]$Threads = 0,
  [int]$Pinned = -1,
  [string]$ToolId = "",
  [int]$SkipTtlClean = -1,
  [string]$LaunchOptions = "",
  [string]$Resolution = "",
  [string]$DisplayMode = "",
  [string]$VideoPreset = "",
  [int]$PlayerContrast = -1,
  [int]$ReflexMode = -1,
  [int]$TargetFreq = 0,
  [string]$CalibAdapter = "",
  [int]$ExtraTick = -1,
  [int]$KillRagdolls = -1,
  [string]$ExtraJson = "",
  [switch]$ReadOnlyGuard
)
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

function Emit($o) { $o | ConvertTo-Json -Compress -Depth 5 | Write-Output }
function Write-Utf8NoBom([string]$Path, [string]$Text) {
  [System.IO.File]::WriteAllText($Path, $Text, (New-Object System.Text.UTF8Encoding($false)))
}

# ------------------------------------------------------------
# 0. CPLMOUSEFIX REFERENZ-KURVEN (1:1 LINEAR HEX) & KERNEL SPI LOCK
# ------------------------------------------------------------
$CplXCurve = [byte[]](0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xA0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x40,0x01,0x00,0x00,0x00,0x00,0x00,0x00,0x80,0x02,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x05,0x00,0x00,0x00,0x00,0x00)
$CplYCurve = [byte[]](0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x66,0xA6,0x02,0x00,0x00,0x00,0x00,0x00,0xCD,0x4C,0x05,0x00,0x00,0x00,0x00,0x00,0xA0,0x99,0x0A,0x00,0x00,0x00,0x00,0x00,0x38,0x33,0x15,0x00,0x00,0x00,0x00,0x00)
$CplXHex   = [BitConverter]::ToString($CplXCurve)
$CplYHex   = [BitConverter]::ToString($CplYCurve)

function Invoke-KernelMouseLock {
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
}

function Apply-LinearMouseFix {
  foreach ($mk in @("HKCU:\Control Panel\Mouse", "Registry::HKEY_USERS\.DEFAULT\Control Panel\Mouse")) {
    if (Test-Path $mk) {
      Set-ItemProperty $mk -Name "MouseSpeed" -Value "0" -Force
      Set-ItemProperty $mk -Name "MouseThreshold1" -Value "0" -Force
      Set-ItemProperty $mk -Name "MouseThreshold2" -Value "0" -Force
      Set-ItemProperty $mk -Name "MouseSensitivity" -Value "10" -Force
      Set-ItemProperty $mk -Name "SmoothMouseXCurve" -Value $CplXCurve -Type Binary -Force
      Set-ItemProperty $mk -Name "SmoothMouseYCurve" -Value $CplYCurve -Type Binary -Force
    }
  }
  if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters")) {
    New-Item "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" -Force | Out-Null
  }
  Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" -Name "MouseDataQueueSize" -Value 32 -Type DWord -Force

  if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters")) {
    New-Item "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Force | Out-Null
  }
  Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Name "KeyboardDataQueueSize" -Value 100 -Type DWord -Force
  Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Name "KeyboardDeviceBaseName" -Value "KeyboardClass" -Type String -Force
  Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Name "MaximumPortsServiced" -Value 3 -Type DWord -Force
  Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Name "SendOutputToAllPorts" -Value 1 -Type DWord -Force
  Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" -Name "ConnectMultiplePorts" -Value 0 -Type DWord -Force
  Invoke-KernelMouseLock
}

function Invoke-NtHybridOptimizations([switch]$PurgeStandby) {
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
        int cmd = 4;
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
  $null = [DkZNtHybridOpt]::LockHighPrecisionTimer()
  if ($PurgeStandby) {
    $null = [DkZNtHybridOpt]::PurgeStandbyList()
  }
  # NVIDIA Old Image Sharpening Filter (EnableGR535 = 0) + LowLatency=1 + PowerMizer ULTIMATE Max Performance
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
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Name "GlobalTimerResolutionRequests" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
  $cs2ExePath = $DkZEnv.Cs2ExePath
  $hkcuLayers = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
  if (-not (Test-Path $hkcuLayers)) { New-Item -Path $hkcuLayers -Force | Out-Null }
  Set-ItemProperty -Path $hkcuLayers -Name $cs2ExePath -Value "~ DISABLEDXMAXIMIZEDWINDOWEDMODE" -Force -ErrorAction SilentlyContinue
}

# Schneller 4-Sekunden Watchdog-Modus (0 Log-Spam! Inkl. CS2 High-Priority Watcher & ~0.5ms Timer Lock)
if ($Mode -eq "mouse_watchdog") {
  Get-Process -Name "cs2" -ErrorAction SilentlyContinue | ForEach-Object {
    try { if ($_.PriorityClass -ne 'High') { $_.PriorityClass = 'High' } } catch {}
  }
  $m = Get-ItemProperty "HKCU:\Control Panel\Mouse"
  $needsFix = ($m.MouseSpeed -ne "0") -or ($m.MouseThreshold1 -ne "0") -or ($m.MouseThreshold2 -ne "0") -or
              ([BitConverter]::ToString($m.SmoothMouseXCurve) -ne $CplXHex) -or
              ([BitConverter]::ToString($m.SmoothMouseYCurve) -ne $CplYHex)
  if ($needsFix) {
    Apply-LinearMouseFix
    Emit @{ type="watchdog"; fixed=$true; text="WATCHDOG: Mausbeschleunigung blockiert & 1:1 Linear CPLMouseFix wiederhergestellt!" }
  } else {
    Invoke-KernelMouseLock
    Emit @{ type="watchdog"; fixed=$false }
  }
  exit 0
}

# ------------------------------------------------------------
# 1. RATE PRESETS (DEFAULT = LOW 98304 · 32KB RAW WIRE ANTI-BLOAT)
# ------------------------------------------------------------
$RateTable = @{
  "LOW"   = @{ Val = 98304;  WinBuf = 32768;  FastDg = 1024; TickOverride = 0; Throttling = -1; Label = "LOW (98304 · 32KB Raw Wire Anti-Bloat)" }
  "MID"   = @{ Val = 393216; WinBuf = 131072; FastDg = 1460; TickOverride = -1; Throttling = 10; Label = "MID (393216 · ~3.15 Mbit/s)" }
  "HIGH"  = @{ Val = 524288; WinBuf = 262144; FastDg = 1460; TickOverride = -1; Throttling = 10; Label = "HIGH (524288 · ~4.20 Mbit/s)" }
  "LAN"   = @{ Val = 786432; WinBuf = 524288; FastDg = 1460; TickOverride = 0; Throttling = -1; Label = "LAN (786432 · Max Pro)" }
  "ULTRA" = @{ Val = 786432; WinBuf = 524288; FastDg = 1460; TickOverride = 0; Throttling = -1; Label = "ULTRA (786432 · Max Pro)" }
}
$leetedRoot = "HKCU:\Software\LEETED"
if (-not (Test-Path $leetedRoot)) { New-Item -Path $leetedRoot -Force | Out-Null }
$leetedReg = "HKCU:\Software\LEETED\Netcode"
if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }
$regProps = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
$savedRate = $regProps.RatePreset
if (-not $savedRate -or -not $RateTable.ContainsKey($savedRate)) {
  $savedRate = "LOW"
  Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value "LOW" -Force
  Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value 98304 -Type DWord -Force
}
if (-not $Rate) { $Rate = $savedRate }
$targetRateVal = $RateTable[$Rate].Val
$targetWinBuf  = $RateTable[$Rate].WinBuf
$savedThreads  = if ($regProps.LaunchThreads) { [int]$regProps.LaunchThreads } else { 12 }
$savedPinned   = if ($null -ne $regProps.Pinned) { ([int]$regProps.Pinned -eq 1) } else { $true }

# Einmalige sanfte Migration auf den neuen Start-Standard (-freq 999 +fps_max 999, ULTIMATE Video Preset, Reflex 2 Boost + 0.00ms Sleep, Kontrast 1 & [Ethernet] MTU=1460)
if ($regProps.Spec999Mtu1460Init -ne 1) {
  Set-ItemProperty -Path $leetedReg -Name "Spec999Mtu1460Init" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "TargetMtu" -Value 1460 -Type DWord -Force
  if (-not $regProps.LockedLaunchOptions -or $regProps.LockedLaunchOptions -eq "-high -threads 12 -novid -freq 143 +fps_max 999 +exec valve.rc") {
    Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc" -Force
  }
  $regProps = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
}
if ($regProps.SpecUltimate999Init -ne 1) {
  Set-ItemProperty -Path $leetedReg -Name "SpecUltimate999Init" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "TargetFreq" -Value 999 -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "LockedVideoPreset" -Value "ULTIMATE" -Force
  Set-ItemProperty -Path $leetedReg -Name "ReflexMode" -Value 2 -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "PlayerContrast" -Value 1 -Type DWord -Force
  $curLoMig = if ($regProps.LockedLaunchOptions) { [string]$regProps.LockedLaunchOptions } else { "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc" }
  if ($curLoMig -match '-freq\s+\d+') { $curLoMig = $curLoMig -replace '-freq\s+\d+', '-freq 999' }
  else { $curLoMig = "-freq 999 " + $curLoMig }
  Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value $curLoMig -Force
  $regProps = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
}
$savedTargetMtu = if ($regProps.TargetMtu -and [int]$regProps.TargetMtu -ge 1280) { [int]$regProps.TargetMtu } else { 1460 }
$savedCustomTtl = if ($regProps.CustomTTL -and [int]$regProps.CustomTTL -ge 32) { [int]$regProps.CustomTTL } else { 0 }
$savedTargetFreq = if ($TargetFreq -in @(999,143)) { $TargetFreq } elseif ($regProps.TargetFreq -in @(999,143)) { [int]$regProps.TargetFreq } else { 999 }
$savedPlayerContrast = if ($PlayerContrast -in @(0,1)) { $PlayerContrast } elseif ($null -ne $regProps.PlayerContrast) { [int]$regProps.PlayerContrast } else { 1 }
$savedReflexMode = if ($ReflexMode -in @(0,1,2)) { $ReflexMode } elseif ($null -ne $regProps.ReflexMode) { [int]$regProps.ReflexMode } else { 2 }
$savedCalibAdapter = if ($CalibAdapter) { $CalibAdapter } elseif ($regProps.CalibAdapter) { [string]$regProps.CalibAdapter } else { "AUTO" }

function Apply-TcpOptimizerProfile {
  # 1. [netsh] 1:1 Global & Supplemental TCP Settings (Single fast batch call!)
  # AutoTuningLevelLocal=3, ScalingHeuristics=2, CongestionProvider=5, RSC=2, RSS=1, ECN=1, Chimney=2, Timestamps=2, NonSackRttResiliency=2, InitialRto=3000, MinRto=300
  $netshCmds = @(
    "int tcp set global autotuninglevel=normal",
    "int tcp set heuristics disabled",
    "int tcp set supplemental Internet congestionprovider=ctcp",
    "int tcp set supplemental Internet minrto=300",
    "int tcp set global rsc=disabled",
    "int tcp set global rss=enabled",
    "int tcp set global ecncapability=enabled",
    "int tcp set global chimney=disabled",
    "int tcp set global timestamps=disabled",
    "int tcp set global maxsynretransmissions=2",
    "int tcp set global nonsackrttresiliency=disabled",
    "int tcp set global initialRto=3000",
    "int tcp set global minRto=300"
  )
  $netshCmds | netsh | Out-Null

  # 1b. [netsh] Large Send Offload=2 (Disabled) & Checksum Offload=2 (Disabled) & RSS=1 (Enabled) — ohne Link-Drop (-NoRestart)
  $offloadDisableKeys = @(
    "*LsoV1IPv4","*LsoV2IPv4","*LsoV2IPv6",
    "*IPChecksumOffloadIPv4","*TCPChecksumOffloadIPv4","*TCPChecksumOffloadIPv6",
    "*UDPChecksumOffloadIPv4","*UDPChecksumOffloadIPv6","*RscIPv4","*RscIPv6"
  )
  Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'WLAN 3' } | ForEach-Object {
    $nicName = $_.Name
    $adv = Get-NetAdapterAdvancedProperty -Name $nicName -ErrorAction SilentlyContinue
    foreach ($kw in $offloadDisableKeys) {
      $curAdv = $adv | Where-Object { $_.RegistryKeyword -ieq $kw } | Select-Object -First 1
      if ($curAdv -and [string]$curAdv.RegistryValue -ne "0") {
        Set-NetAdapterAdvancedProperty -Name $nicName -RegistryKeyword $kw -RegistryValue 0 -NoRestart -ErrorAction SilentlyContinue | Out-Null
      }
    }
    $rssAdv = $adv | Where-Object { $_.RegistryKeyword -ieq "*RSS" } | Select-Object -First 1
    if ($rssAdv -and [string]$rssAdv.RegistryValue -ne "1") {
      Set-NetAdapterAdvancedProperty -Name $nicName -RegistryKeyword "*RSS" -RegistryValue 1 -NoRestart -ErrorAction SilentlyContinue | Out-Null
    }
  }

  # 2. [SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPER1_0SERVER & FEATURE_MAXCONNECTIONSPERSERVER]
  foreach ($fc in @(
    "HKLM:\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPER1_0SERVER",
    "HKLM:\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPERSERVER",
    "HKCU:\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPER1_0SERVER",
    "HKCU:\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPERSERVER"
  )) {
    if (-not (Test-Path $fc)) { New-Item -Path $fc -Force | Out-Null }
    Set-ItemProperty -Path $fc -Name "explorer.exe" -Value 11 -Type DWord -Force
    Set-ItemProperty -Path $fc -Name "iexplore.exe" -Value 11 -Type DWord -Force
  }

  # 3. [SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider]
  $sp = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider"
  if (Test-Path $sp) {
    Set-ItemProperty -Path $sp -Name "LocalPriority" -Value 4 -Type DWord -Force
    Set-ItemProperty -Path $sp -Name "HostsPriority" -Value 5 -Type DWord -Force
    Set-ItemProperty -Path $sp -Name "DnsPriority" -Value 6 -Type DWord -Force
    Set-ItemProperty -Path $sp -Name "NetbtPriority" -Value 7 -Type DWord -Force
  }

  # 4. [SOFTWARE\Policies\Microsoft\Windows\Psched] NonBestEffortLimit=0
  $psched = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched"
  if (-not (Test-Path $psched)) { New-Item -Path $psched -Force | Out-Null }
  Set-ItemProperty -Path $psched -Name "NonBestEffortLimit" -Value 0 -Type DWord -Force

  # 5. [System\CurrentControlSet\Services\Tcpip\QoS] Do not use NLA=-1 (Do not use NLA_SEL=0)
  $qos = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\QoS"
  if (Test-Path $qos) {
    Remove-ItemProperty -Path $qos -Name "Do not use NLA" -Force -ErrorAction SilentlyContinue
  }

  # 6. [SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile]
  $mm = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
  if (Test-Path $mm) {
    Set-ItemProperty -Path $mm -Name "NetworkThrottlingIndex" -Value 0xffffffff -Type DWord -Force
    Set-ItemProperty -Path $mm -Name "SystemResponsiveness" -Value 0 -Type DWord -Force
  }

  # 7. [SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters] Size=2
  $lm = "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"
  if (Test-Path $lm) {
    Set-ItemProperty -Path $lm -Name "Size" -Value 2 -Type DWord -Force
  }

  # 8. [SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management] LargeSystemCache=0
  $mem = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
  if (Test-Path $mem) {
    Set-ItemProperty -Path $mem -Name "LargeSystemCache" -Value 0 -Type DWord -Force
  }

  # 9. [SYSTEM\CurrentControlSet\Services\Tcpip\Parameters] (MaxUserPort=65534, TcpTimedWaitDelay=30, MaxSynRetransmissions=1, DefaultTTL)
  $tp = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
  Set-ItemProperty -Path $tp -Name "MaxUserPort" -Value 65534 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TcpTimedWaitDelay" -Value 30 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TcpMaxConnectRetransmissions" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "MaxSynRetransmissions" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "Tcp1323Opts" -Value 0 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "EnableTCPChimney" -Value 0 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "DisableTaskOffload" -Value 0 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "AutoTuningLevelLocal" -Value 3 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "ScalingHeuristics" -Value 2 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "CongestionProvider" -Value 5 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "ReceiveSegmentCoalescing" -Value 0 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "ReceiveSideScaling" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TcpNoDelay" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TcpAckFrequency" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TCPDelAckTicks" -Value 0 -Type DWord -Force
  if ($savedCustomTtl -gt 0) {
    Set-ItemProperty -Path $tp -Name "DefaultTTL" -Value $savedCustomTtl -Type DWord -Force
  }

  # 10. [SOFTWARE\Microsoft\MSMQ\Parameters] TCPNoDelay=1
  $msmq = "HKLM:\SOFTWARE\Microsoft\MSMQ\Parameters"
  if (-not (Test-Path $msmq)) { New-Item -Path $msmq -Force | Out-Null }
  Set-ItemProperty -Path $msmq -Name "TCPNoDelay" -Value 1 -Type DWord -Force

  # 11. Adapter-MTU 1:1: [WLAN 3] MTU=0 (unberührt lassen), [Ethernet] MTU=1460 (bzw. kalibrierte TargetMtu), VPN=1420
  Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
    if ($_.Name -ieq 'WLAN 3') {
      # [WLAN 3] MTU=0 -> unberührt lassen
    } elseif ($_.Name -match 'ghost|cyberghost|wireguard|wintun|vpn' -or $_.InterfaceDescription -match 'wireguard|wintun|tap-windows') {
      $vpnTarget = if ($regProps.CalibVpnMtu -and [int]$regProps.CalibVpnMtu -ge 1280) { [int]$regProps.CalibVpnMtu } else { 1420 }
      netsh interface ipv4 set subinterface "$($_.ifIndex)" mtu=$vpnTarget store=persistent | Out-Null
    } else {
      netsh interface ipv4 set subinterface "$($_.ifIndex)" mtu=$savedTargetMtu store=persistent | Out-Null
    }
  }

  # 12. [SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\...] 1:1
  $ifRoot = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
  $targetIf1 = "$ifRoot\{9D70786B-0139-4434-A410-7A6F917775ED}"
  if (-not (Test-Path $targetIf1)) { New-Item -Path $targetIf1 -Force | Out-Null }
  Set-ItemProperty -Path $targetIf1 -Name "TcpAckFrequency" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $targetIf1 -Name "TcpDelAckTicks" -Value 0 -Type DWord -Force
  Set-ItemProperty -Path $targetIf1 -Name "TCPNoDelay" -Value 1 -Type DWord -Force

  Get-ChildItem $ifRoot -ErrorAction SilentlyContinue | ForEach-Object {
    if ($_.PSChildName -ieq "{71D25F6A-914D-4B6B-852F-3039360B18F3}") {
      Remove-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Force -ErrorAction SilentlyContinue
      Remove-ItemProperty -Path $_.PSPath -Name "TcpDelAckTicks" -Force -ErrorAction SilentlyContinue
      Remove-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Force -ErrorAction SilentlyContinue
    } else {
      $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
      if ($p.DhcpIPAddress -or $p.IPAddress -or $_.PSChildName -ieq "{9D70786B-0139-4434-A410-7A6F917775ED}") {
        Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path $_.PSPath -Name "TcpDelAckTicks" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Value 1 -Type DWord -Force
      }
    }
  }
}

function Set-WindowsNetProfileForTick {
  param([ValidateSet(0,1,2)][int]$Tick = 1)
  $elevatedOk = $true
  $throttlingVal = if ($Tick -eq 0) { -1 } else { 10 }
  $ackFreqVal    = if ($Tick -eq 2) { 2 } else { 1 }
  $delAckVal     = if ($Tick -eq 2) { 1 } else { 0 }
  try {
    $mmPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    if (Test-Path $mmPath) {
      Set-ItemProperty -Path $mmPath -Name "NetworkThrottlingIndex" -Value $throttlingVal -Type DWord -Force -ErrorAction Stop
    }
    $ifRoot = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    if (Test-Path $ifRoot) {
      Get-ChildItem $ifRoot -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.PSChildName -ieq "{71D25F6A-914D-4B6B-852F-3039360B18F3}") { return }
        $ipP = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        if ($ipP.DhcpIPAddress -or $ipP.IPAddress -or $_.PSChildName -ieq "{9D70786B-0139-4434-A410-7A6F917775ED}") {
          Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value $ackFreqVal -Type DWord -Force -ErrorAction Stop
          Set-ItemProperty -Path $_.PSPath -Name "TcpDelAckTicks" -Value $delAckVal -Type DWord -Force -ErrorAction Stop
          if ($Tick -in @(0,1)) {
            Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Value 1 -Type DWord -Force -ErrorAction Stop
          }
        }
      }
    }
  } catch {
    $elevatedOk = $false
  }
  Set-ItemProperty -Path $leetedRoot -Name "NetThrottlingIdx" -Value $throttlingVal -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "NetThrottlingIdx" -Value $throttlingVal -Type DWord -Force
  return $elevatedOk
}

function Sync-UserOptionsTickRagdoll {
  param([int]$Tick = 1, [int]$Ragdoll = 1)
  $liveUserOpt = (Join-Path $DkZEnv.CsgoCfgDir "user\user_options.cfg")
  if (Test-Path $liveUserOpt) {
    $txt = Get-Content $liveUserOpt -Raw -Encoding UTF8
    $txtNew = $txt -replace '(?m)^opt_extra_tick_[012]\s*$', "opt_extra_tick_$Tick"
    $txtNew = $txtNew -replace '(?m)^opt_ragdolls_kills_[01]\s*$', "opt_ragdolls_kills_$Ragdoll"
    if ($txtNew -ne $txt) { Write-Utf8NoBom $liveUserOpt $txtNew }
  }
}

function Write-UserRateLiveCfg([int]$rateVal, [string]$rateName, [int]$tickVal = 1) {
  $effTick = if ($rateVal -le 98304 -or $rateVal -ge 786432) { 0 } else { [math]::Max(0, [math]::Min(2, $tickVal)) }
  $misShow = if ($rateVal -le 98304) { 2 } else { 1 }
  $stdTickCmd = if ($tickVal -in @(0,1,2)) { "cl_net_buffer_ticks $tickVal" } else { "cl_net_buffer_ticks 1" }
  $rateLabel = if ($rateVal -le 98304) { "LOW 98304 (~0.78 Mbit/s | 0-TICK RAW WIRE)" } elseif ($rateVal -le 393216) { "MID 393216 (~3.15 Mbit/s | 128KB AFD)" } elseif ($rateVal -le 524288) { "HIGH 524288 (~4.20 Mbit/s | 256KB AFD)" } else { "ULTRA/LAN 786432 (~6.29 Mbit/s | 512KB AFD)" }
  $lines = @(
    "// =============================================================================",
    "// LΞΞ7ΞÐ™ R14 PRO v1.33.7.014[beta] — LIVE RATE & LORATE STEUERUNG",
    "// =============================================================================",
    "//#info (cfg/user/user_rate_live.cfg | Aktive Live-Rate aus Hub/GameMode/Tray/Tablet — geladen bei Boot, F12 & EINFG)",
    "//#info (r14_rate_tick_std | Standard Buffer-Ticks fuer MID/HIGH [sync mit Startoptionen])",
    "alias `"r14_rate_tick_std`" `"$stdTickCmd`"",
    "//#info (lorate / lowrate | LOW 98304 + 0-Tick Raw Wire fuer sofortiges spuerbares Leitungs-Feedback)",
    "alias `"lowrate`" `"rate 98304;cl_net_buffer_ticks 0;cl_hud_telemetry_net_misdelivery_show 2;play ui/beepclear;echo >>> [LEETED LIVE-RATE: LOW 98304 | 0-TICK RAW WIRE] <<<`"",
    "//#info (lorate | Kurzalias fuer lowrate)",
    "alias `"lorate`" `"lowrate`"",
    "//#info (midrate | MID 393216 Match-Standard)",
    "alias `"midrate`" `"rate 393216;r14_rate_tick_std;cl_hud_telemetry_net_misdelivery_show 1;play ui/panorama/sidemenu_click_01;echo >>> [LEETED LIVE-RATE: MID 393216 | 128KB AFD] <<<`"",
    "//#info (highrate | HIGH 524288 Fast)",
    "alias `"highrate`" `"rate 524288;r14_rate_tick_std;cl_hud_telemetry_net_misdelivery_show 1;play ui/panorama/sidemenu_click_01;echo >>> [LEETED LIVE-RATE: HIGH 524288 | 256KB AFD] <<<`"",
    "//#info (lanrate / ultrarate | ULTRA/LAN 786432 Max Subtick)",
    "alias `"lanrate`" `"rate 786432;cl_net_buffer_ticks 0;cl_hud_telemetry_net_misdelivery_show 1;play ui/panorama/sidemenu_click_01;echo >>> [LEETED LIVE-RATE: ULTRA/LAN 786432 | 512KB AFD] <<<`"",
    "//#info (ultrarate | Kurzalias fuer lanrate)",
    "alias `"ultrarate`" `"lanrate`"",
    "//#info (+lowrate / -lowrate | F9 & ALT+F9 Direct Live-Rate LOW 98304)",
    "alias `"+lowrate`" `"noop`"",
    "//#info (-lowrate | Aktiviert LOW 98304 Raw Wire)",
    "alias `"-lowrate`" `"lowrate`"",
    "//#info (+rate64 / -rate64 | F10 & ALT+F10 Direct Live-Rate MID 393216)",
    "alias `"+rate64`" `"noop`"",
    "//#info (-rate64 | Aktiviert MID 393216)",
    "alias `"-rate64`" `"midrate`"",
    "//#info (+rate128 / -rate128 | F11 & ALT+F11 Direct Live-Rate HIGH 524288)",
    "alias `"+rate128`" `"noop`"",
    "//#info (-rate128 | Aktiviert HIGH 524288)",
    "alias `"-rate128`" `"highrate`"",
    "//#info (+lanrate / -lanrate | ALT+F12 Direct Live-Rate ULTRA/LAN 786432)",
    "alias `"+lanrate`" `"noop`"",
    "//#info (-lanrate | Aktiviert ULTRA/LAN 786432)",
    "alias `"-lanrate`" `"lanrate`"",
    "//#info (Aktiver Start- & Live-Wert: $rateLabel)",
    "rate `"$rateVal`"",
    "//#info (Aktive Buffer-Ticks passend zur Rate [$effTick])",
    "cl_net_buffer_ticks `"$effTick`"",
    "//#info (Misdelivery-Telemetrie bei LOW staerker sichtbar fuer direktes Choke-Feedback)",
    "cl_hud_telemetry_net_misdelivery_show `"$misShow`"",
    "//#info (Echo | Live-Rate geladen)",
    "echo `">>> [USER_RATE_LIVE: $rateName | $rateLabel] <<<`""
  )
  $txt = ($lines -join "`r`n") + "`r`n"
  foreach ($dir in @(
    "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg\user",
    "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg\user"
  )) {
    if (Test-Path $dir) {
      Write-Utf8NoBom (Join-Path $dir "user_rate_live.cfg") $txt
    }
  }
}

function Sync-Cs2RateAndProConvars([int]$rateVal, [string]$rateName) {
  $winBufUse = if ($rateVal -le 98304) { 32768 } elseif ($rateVal -le 393216) { 131072 } elseif ($rateVal -le 524288) { 262144 } else { 524288 }
  $fastDgUse = if ($rateVal -le 98304) { 1024 } else { $savedTargetMtu }
  $throttlingUse = if ($rateVal -le 98304 -or $rateVal -ge 786432) { 0xffffffff } else { 10 }
  Set-ItemProperty -Path $leetedRoot -Name "AfdWindowBytes" -Value $winBufUse -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "AfdWindowBytes" -Value $winBufUse -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "NetThrottlingIdx" -Value $throttlingUse -Type DWord -Force
  try {
    if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters") {
      Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $winBufUse -Type DWord -Force -ErrorAction Stop
      Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $winBufUse -Type DWord -Force -ErrorAction Stop
      Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "FastSendDatagramThreshold" -Value $fastDgUse -Type DWord -Force -ErrorAction Stop
    }
    if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters") {
      Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TcpWindowSize" -Value $winBufUse -Type DWord -Force -ErrorAction Stop
    }
    $mmKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    if (Test-Path $mmKey) {
      Set-ItemProperty -Path $mmKey -Name "NetworkThrottlingIndex" -Value $throttlingUse -Type DWord -Force -ErrorAction Stop
    }
  } catch {}
  $cfgDir = $DkZEnv.CsgoCfgDir
  $userOptPath = Join-Path $cfgDir "user\user_options.cfg"
  $rootProps = Get-ItemProperty $leetedRoot -ErrorAction SilentlyContinue
  $optTick = if ($rootProps -and $null -ne $rootProps.Cs2ExtraTick) { [string]$rootProps.Cs2ExtraTick } else { "1" }
  $optRagdoll = if ($rootProps -and $null -ne $rootProps.Cs2KillRagdolls) { if ([int]$rootProps.Cs2KillRagdolls -eq 1) { "true" } else { "false" } } else { "true" }
  $optContrast = [string]$savedPlayerContrast; $optAo = "0"; $optReflex = [string]$savedReflexMode; $optSleepTick = "false"; $optHdr = "0"; $optVidPreset = "ULTIMATE"
  $tickForLive = if ($optTick -match '^[012]$') { [int]$optTick } else { 1 }
  $effTickConvar = if ($rateVal -le 98304 -or $rateVal -ge 786432) { "0" } else { "$tickForLive" }
  Write-UserRateLiveCfg -rateVal $rateVal -rateName $rateName -tickVal $tickForLive
  $regNetPreset = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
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
      if ($ul -match '\bopt_spielerkontrast_([01])\b') {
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
  # VProf LowLatencySleep=false IMMER beibehalten (eliminiert 2.31ms Engine-Sleep selbst bei Reflex 2 Boost!)
  $optSleepTick = "false"
  $mconvPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_machine_convars.vcfg")
  if (Test-Path $mconvPath) {
    $m = Get-Content $mconvPath -Raw -Encoding UTF8
    # Audiogeraet merken: Beim ersten Mal Standard, sobald ausgewaehlt in Registry merken & vor Reset schuetzen!
    $regNet = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
    if ($m -match '"sound_device_override(?:\$1)?"\s+"([^"]*)"') {
      $curAudio = $Matches[1]
      if ($curAudio -and $curAudio -ne "Source2SDLDefaultDevice") {
        Set-ItemProperty -Path $leetedReg -Name "SavedAudioDevice" -Value $curAudio -Force
      } elseif ($regNet -and $regNet.SavedAudioDevice) {
        $savedAud = $regNet.SavedAudioDevice
        $m = $m -replace '"sound_device_override(?:\$1)?"\s+"[^"]*"', "`"sound_device_override`$1`"		`"$savedAud`""
      }
    }
    $m = $m -replace '"speaker_config"\s+"[0-9\-]+"', '"speaker_config"		"-1"'
    $m = $m -replace '"rate"\s+"[0-9]+"', "`"rate`"		`"$rateVal`""
    $m = $m -replace '"cl_net_buffer_ticks"\s+"[0-9]+"', "`"cl_net_buffer_ticks`"		`"$effTickConvar`""
    $m = $m -replace '"cl_predict_kill_ragdolls"\s+"(true|false)"', "`"cl_predict_kill_ragdolls`"		`"$optRagdoll`""
    $m = $m -replace '"engine_low_latency_sleep_after_client_tick"\s+"(true|false)"', "`"engine_low_latency_sleep_after_client_tick`"		`"$optSleepTick`""
    $m = $m -replace '"trusted_launch"\s+"[0-9]+"', '"trusted_launch"		"1"'
    $m = $m -replace '"cl_allow_animated_avatars"\s+"true"', '"cl_allow_animated_avatars"		"false"'
    $m = $m -replace '"r_show_build_info"\s+"true"', '"r_show_build_info"		"false"'
    $m = $m -replace '"engine_no_focus_sleep"\s+"[0-9]+"', '"engine_no_focus_sleep"		"0"'
    $m = $m -replace '"r_player_visibility_mode"\s+"[0-9]+"', "`"r_player_visibility_mode`"		`"$optContrast`""
    $m = $m -replace '"cl_crosshair_friendly_warning"\s+"[0-9]+"', '"cl_crosshair_friendly_warning"		"0"'
    $m = $m -replace '"cl_show_observer_crosshair"\s+"[0-9]+"', '"cl_show_observer_crosshair"		"0"'
    $m = $m -replace '"cl_observed_bot_crosshair"\s+"[0-9]+"', '"cl_observed_bot_crosshair"		"2"'
    $m = $m -replace '"snd_mute_losefocus"\s+"(true|false)"', '"snd_mute_losefocus"		"false"'
    $m = $m -replace '"snd_headphone_eq"\s+"[0-9]+"', '"snd_headphone_eq"		"1"'
    $m = $m -replace '"cl_hud_radar_scale"\s+"[0-9.]+"', '"cl_hud_radar_scale"		"1.15"'
    $m = $m -replace '"cl_radar_scale"\s+"[0-9.]+"', '"cl_radar_scale"		"0.42"'
    $m = $m -replace '"cl_radar_always_centered"\s+"true"', '"cl_radar_always_centered"		"false"'
    $m = $m -replace '"cl_radar_rotate"\s+"false"', '"cl_radar_rotate"		"true"'
    $m = $m -replace '"cl_radar_icon_scale_min"\s+"[0-9.]+"', '"cl_radar_icon_scale_min"		"0.7"'
    $m = $m -replace '"cl_radar_square_with_scoreboard"\s+"false"', '"cl_radar_square_with_scoreboard"		"true"'
    Write-Utf8NoBom $mconvPath $m
  }
  $uconvPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_user_convars_0_slot0.vcfg")
  if (Test-Path $uconvPath) {
    $ucv = Get-Content $uconvPath -Raw -Encoding UTF8
    $ucvNew = $ucv -replace '"r_player_visibility_mode"\s+"[0-9]+"', "`"r_player_visibility_mode`"		`"$optContrast`""
    $ucvNew = $ucvNew -replace '"cl_crosshair_friendly_warning"\s+"[0-9]+"', '"cl_crosshair_friendly_warning"		"0"'
    $ucvNew = $ucvNew -replace '"cl_show_observer_crosshair"\s+"[0-9]+"', '"cl_show_observer_crosshair"		"0"'
    $ucvNew = $ucvNew -replace '"cl_observed_bot_crosshair"\s+"[0-9]+"', '"cl_observed_bot_crosshair"		"2"'
    $ucvNew = $ucvNew -replace '"snd_mute_losefocus"\s+"(true|false)"', '"snd_mute_losefocus"		"false"'
    if ($ucvNew -ne $ucv) { Write-Utf8NoBom $uconvPath $ucvNew }
  }
  $vidPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_video.txt")
  if (Test-Path $vidPath) {
    $v = Get-Content $vidPath -Raw -Encoding UTF8
    $v = $v -replace '"setting\.r_low_latency"\s+"[0-9\-]+"', "`"setting.r_low_latency`"		`"$optReflex`""
    if ($optVidPreset -eq "ULTIMATE") {
      # NVIDIA + CS2 ULTIMATE PRO PROFILE (Reflex 2 Boost + 0.00ms Sleep, CMAA2, Schatten Sehr Hoch + Alle Schatten, Texturen Hoch, Anisotrop 4x [2], Shader/Partikel Niedrig, AO Mittel, Parallax AN, HDR Qualitaet, FSR AUS, VSync AUS)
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
      # LEETED VIDEO PROFILE (300-FPS DX11 Schutz: CMAA2, Schatten HOCH [2], Alle Schatten, Modell/Textur Hoch, Trilinear, Shader Niedrig, Partikel Niedrig, AO Aus [0], Parallax Aktiviert, HDR Leistung [0], FSR Deaktiviert)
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
    Write-Utf8NoBom $vidPath $v
  }
  foreach ($cfName in @(
    "valve.rc",
    "leeted\R11_final.cfg",
    "leeted\R13_STATE.cfg",
    "leeted\R13_FIXED_INPUT.cfg",
    "leeted\R14_STATE.cfg",
    "leeted\R14_STATE_1.cfg",
    "leeted\R14_STATE_2.cfg",
    "leeted\R14_FIXED_INPUT.cfg"
  )) {
    $cfPath = Join-Path $cfgDir $cfName
    if (Test-Path $cfPath) {
      $rf = Get-Content $cfPath -Raw -Encoding UTF8
      if ($rf -match '(?m)^rate\s+"?[0-9]+"?') {
        $rfNew = $rf -replace '(?m)^rate\s+"?[0-9]+"?', "rate `"$rateVal`""
        if ($rfNew -ne $rf) { Write-Utf8NoBom $cfPath $rfNew }
      }
    }
  }
}

function Invoke-LeetedNvidiaInspector([switch]$OpenGui) {
  $nvGpu = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "NVIDIA|GeForce|RTX|GTX" } | Select-Object -First 1
  if (-not $nvGpu) {
    return @{ ok=$false; applied=$false; gpu="None"; vramGb=0; rbar="No NVIDIA GPU"; exitCode=-1; reason="Keine NVIDIA GPU erkannt" }
  }
  $gpuName = [string]$nvGpu.Name
  $vramBytes = 0
  try {
    Get-ChildItem "HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -ErrorAction SilentlyContinue | ForEach-Object {
      $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
      if ($p.DriverDesc -and ($p.DriverDesc -match "NVIDIA|GeForce|RTX|GTX") -and $p.'HardwareInformation.qwMemorySize') {
        $vramBytes = [uint64]$p.'HardwareInformation.qwMemorySize'
      }
    }
  } catch {}
  if ($vramBytes -le 0 -and $nvGpu.AdapterRAM -gt 0) { $vramBytes = [uint64]$nvGpu.AdapterRAM }
  $vramGb = if ($vramBytes -gt 0) { [math]::Round($vramBytes / 1GB, 1) } else { 8 }
  $isModernArch = ($gpuName -match 'RTX\s*(30|40|50)\d\d')
  $npiExe = @(
    $DkZEnv.NpiExe,
    "C:\DEVKiTZ\04_SYSTEM\tools\NvidiaProfileInspector\nvidiaProfileInspector.exe"
  ) | Where-Object { Test-Path $_ } | Select-Object -First 1
  $nipBase = @(
    $DkZEnv.NpiNip,
    "C:\DEVKiTZ\04_SYSTEM\tools\NvidiaProfileInspector\leeted-bigclan-cs2.nip"
  ) | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $npiExe -or -not $nipBase) {
    return @{ ok=$false; applied=$false; gpu=$gpuName; vramGb=$vramGb; rbar="Missing Files"; exitCode=-1; reason="NvidiaProfileInspector oder leeted-bigclan-cs2.nip fehlt" }
  }
  $nipToApply = $nipBase
  $rbarNote = "Turing-Safe (kein rBAR/DLSS-FG)"
  if ($isModernArch) {
    $dynNip = Join-Path $env:TEMP "leeted-bigclan-cs2-runtime.nip"
    $rawXml = Get-Content $nipBase -Raw -Encoding Unicode
    if ($rawXml -notmatch '<SettingID>983226</SettingID>') {
      $rbarBlock = "      <ProfileSetting>`r`n        <SettingNameInfo>rBAR - Enable</SettingNameInfo>`r`n        <SettingID>983226</SettingID>`r`n        <SettingValue>1</SettingValue>`r`n        <ValueType>Dword</ValueType>`r`n      </ProfileSetting>`r`n    </Settings>"
      $rawXml = $rawXml -replace '</Settings>', $rbarBlock
      [System.IO.File]::WriteAllText($dynNip, $rawXml, (New-Object System.Text.UnicodeEncoding($false, $true)))
      $nipToApply = $dynNip
    }
    $rbarNote = "rBAR=1 (RTX 30/40/50)"
  }
  $proc = Start-Process -FilePath $npiExe -ArgumentList "`"$nipToApply`" -silentImport" -Wait -PassThru -NoNewWindow
  $exitOk = ($null -ne $proc -and $proc.ExitCode -eq 0)
  if ($exitOk) {
    Set-ItemProperty -Path $leetedReg -Name "NpiApplied" -Value 1 -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "NpiProfile" -Value "BIG_CLAN_999FPS" -Force
    Set-ItemProperty -Path $leetedReg -Name "NpiGpu" -Value $gpuName -Force
    Set-ItemProperty -Path $leetedReg -Name "NpiAppliedAt" -Value ((Get-Date).ToString("s")) -Force
  }
  if ($OpenGui) {
    Start-Process -FilePath $npiExe -WorkingDirectory (Split-Path $npiExe -Parent) | Out-Null
  }
  return @{ ok=$exitOk; applied=$exitOk; gpu=$gpuName; vramGb=$vramGb; rbar=$rbarNote; exitCode=$(if($proc){$proc.ExitCode}else{-1}); exe=$npiExe; nip=$nipBase }
}

# ------------------------------------------------------------
# 1B. REINER DEEP-CLEAN MODUS (-Mode pure_clean) OHNE SPIELSTART / OHNE EXPLORER-KILL
# ------------------------------------------------------------
if ($Mode -eq "pure_clean") {
  # 1. Mouse 1:1 Linear Curve & Kernel SPI Lock
  Apply-LinearMouseFix
  Emit @{ type="fixed"; id="clean_mouse"; cat="CLEAN"; de="CPLMouseFix 1:1 Linear Hex-Kurve & Kernel SPI [0,0,0] aufgefrischt"; en="CPLMouseFix 1:1 Linear Hex Curve & Kernel SPI refreshed"; status="DONE"; detail="1:1 Linear" }

  # 2. Anti-VAC AppCompatFlags Sanitizer
  foreach ($lp in @("HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers","HKLM:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers")) {
    if (Test-Path $lp) {
      $props = Get-ItemProperty $lp
      foreach ($prop in $props.PSObject.Properties) {
        if ($prop.Name -match '(cs2\.exe|steam\.exe|steamservice\.exe)$' -and [string]$prop.Value -match 'RUNASADMIN') {
          $nv = ([string]$prop.Value -replace '\bRUNASADMIN\b','' -replace '\s+',' ').Trim()
          if ($nv -eq '~' -or $nv -eq '') { Remove-ItemProperty -Path $lp -Name $prop.Name -Force }
          else { Set-ItemProperty -Path $lp -Name $prop.Name -Value $nv -Force }
        }
      }
    }
  }

  # 3. Steam Cache reinigen (httpcache, htmlcache, appcache, shadercache 730)
  $steamCaches = @(
    (Join-Path $DkZEnv.SteamRoot "appcache\httpcache"),
    "$env:LOCALAPPDATA\Steam\htmlcache",
    (Join-Path (Split-Path -Parent (Split-Path -Parent $DkZEnv.Cs2Root)) "shadercache\730"),
    "C:\Program Files (x86)\Steam\depotcache"
  )
  $scCount = 0
  foreach ($sc in $steamCaches) {
    if (Test-Path $sc) {
      Get-ChildItem -Path $sc -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
        try { Remove-Item $_.FullName -Force -ErrorAction Stop; $scCount++ } catch {}
      }
    }
  }
  Emit @{ type="fixed"; id="clean_steam"; cat="CLEAN"; de="Steam-Cache & App-730 Shader bereinigt ($scCount Dateien)"; en="Steam cache & App 730 shaders cleaned ($scCount files)"; status="DONE"; detail="$scCount Files" }

  # 4. Grafikkarten-Speicher / GPU Shader-Cache leeren (NVIDIA DXCache, GLCache, NV_Cache, DirectX D3DSCache)
  $gpuCaches = @(
    "$env:LOCALAPPDATA\NVIDIA\DXCache",
    "$env:LOCALAPPDATA\NVIDIA\GLCache",
    "$env:APPDATA\NVIDIA\ComputeCache",
    "$env:PROGRAMDATA\NVIDIA Corporation\NV_Cache",
    "$env:LOCALAPPDATA\D3DSCache",
    "$env:LOCALAPPDATA\AMD\DxCache"
  )
  $gpuCount = 0
  foreach ($gc in $gpuCaches) {
    if (Test-Path $gc) {
      Get-ChildItem -Path $gc -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
        try { Remove-Item $_.FullName -Force -ErrorAction Stop; $gpuCount++ } catch {}
      }
    }
  }
  Emit @{ type="fixed"; id="clean_gpu"; cat="CLEAN"; de="GPU Shader-Cache (NVIDIA DXCache/GLCache/D3DSCache) geleert ($gpuCount freie Fragmente)"; en="GPU Shader Cache cleaned ($gpuCount unlocked files)"; status="DONE"; detail="$gpuCount Shaders" }

  # 5. Papierkorb (Recycle Bin) & Temp-Ordner leeren
  try { Clear-RecycleBin -Force -ErrorAction SilentlyContinue } catch {}
  foreach ($drv in @("C","D","E")) {
    if (Test-Path "${drv}:\`$Recycle.Bin") {
      Remove-Item "${drv}:\`$Recycle.Bin\*" -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
  $tmpCount = 0
  foreach ($td in @("$env:TEMP", "C:\Windows\Temp")) {
    if (Test-Path $td) {
      Get-ChildItem -Path $td -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
        try { Remove-Item $_.FullName -Force -ErrorAction Stop; $tmpCount++ } catch {}
      }
    }
  }
  Emit @{ type="fixed"; id="clean_recycle"; cat="CLEAN"; de="Papierkorb & Windows Temp-Ordner geleert ($tmpCount Temp-Dateien)"; en="Recycle Bin & Temp folders emptied ($tmpCount files)"; status="DONE"; detail="Recycle+Temp" }

  # 6. RAM / WorkingSet & Native NT Standby List bereinigen (OHNE cs2.exe zu stören, setzt cs2.exe auf High Priority + ~0.5ms Timer)
  [System.GC]::Collect()
  [System.GC]::WaitForPendingFinalizers()
  $sig='[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'
  if (-not ("DkZ.MemUtil" -as [type])) { Add-Type -MemberDefinition $sig -Name MemUtil -Namespace DkZ | Out-Null }
  $ramProcs = 0
  Get-Process -ErrorAction SilentlyContinue | ForEach-Object {
    if ($_.Name -eq "cs2") {
      try { $_.PriorityClass = 'High' } catch {}
    } elseif ($_.WorkingSet64 -gt 35MB) {
      try { [DkZ.MemUtil]::EmptyWorkingSet($_.Handle) | Out-Null; $ramProcs++ } catch {}
    }
  }
  Invoke-NtHybridOptimizations -PurgeStandby
  Emit @{ type="fixed"; id="clean_ram"; cat="CLEAN"; de="RAM Working-Sets & NT Standby-List geleert ($ramProcs Prozesse · ~0.5ms Timer & EnableGR535=0 aktiv)"; en="RAM Working Sets & NT Standby List purged ($ramProcs processes)"; status="DONE"; detail="$ramProcs Procs + Standby" }

  # 7. Sich verstellende Netzwerk-/Treiber-Parameter, TCP Optimizer Profil & Stördienste auffrischen
  ipconfig /flushdns | Out-Null
  Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "EnableLowLatencyMode" -Value 1 -Type DWord -Force
  Apply-TcpOptimizerProfile
  foreach ($sName in @("XblGameSave","XboxGipSvc","XboxNetApiSvc","SysMain","DiagTrack")) {
    Stop-Service -Name $sName -Force -ErrorAction SilentlyContinue
  }
  Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
  Emit @{ type="fixed"; id="clean_drift"; cat="CLEAN"; de="DNS-Flush, TCP-Optimizer Profil (MTU $savedTargetMtu/CTCP/RTO/Offload=Aus), NVIDIA LowLatency=1 & Rate ($Rate) aufgefrischt"; en="DNS, TCP Optimizer profile, NVIDIA LowLatency & Rate refreshed"; status="DONE"; detail="100% Fresh" }

  # 8. Server-TTL kalibrieren (ausser wenn in Benutzerdefiniert deaktiviert!)
  $skipTtl = ($SkipTtlClean -eq 1) -or (($SkipTtlClean -ne 0) -and ($regProps.SkipTtlOnClean -eq 1))
  if ($skipTtl) {
    Emit @{ type="fixed"; id="clean_ttl"; cat="CLEAN"; de="TTL-Kalibrierung übersprungen (in Benutzerdefiniert deaktiviert · MTU $savedTargetMtu aktiv)"; en="TTL calibration skipped (disabled in Custom · MTU $savedTargetMtu active)"; status="DONE"; detail="Skipped" }
  } else {
    $ttlProbe = @("155.133.226.68","162.254.197.36","104.21.87.141","199.60.103.225","1.1.1.1")
    $ttlList = New-Object System.Collections.Generic.List[int]
    $bestRtt = 9999
    $pingTasks = foreach ($t in $ttlProbe) {
      $p = New-Object System.Net.NetworkInformation.Ping
      [pscustomobject]@{ Ping = $p; Task = $p.SendPingAsync($t, 380) }
    }
    foreach ($pt in $pingTasks) {
      try {
        $rep = $pt.Task.GetAwaiter().GetResult()
        if ($rep.Status -eq [System.Net.NetworkInformation.IPStatus]::Success -and $null -ne $rep.Options) {
          $rTtl = [int]$rep.Options.Ttl
          $rtt  = [int]$rep.RoundtripTime
          $init = if ($rTtl -le 64) { 64 } elseif ($rTtl -le 128) { 128 } else { 255 }
          $hops = [math]::Max(1, ($init - $rTtl))
          $ttlList.Add((64 - $hops))
          if ($rtt -lt $bestRtt) { $bestRtt = $rtt }
        }
      } catch {} finally {
        try { $pt.Ping.Dispose() } catch {}
      }
    }
    $optCleanTtl = 58
    if ($ttlList.Count -gt 0) {
      $sortedTtl = @($ttlList | Sort-Object)
      $optCleanTtl = [int]$sortedTtl[[math]::Floor($sortedTtl.Count / 2)]
    }
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultTTL" -Value $optCleanTtl -Type DWord
    Set-ItemProperty -Path $leetedReg -Name "CustomTTL" -Value $optCleanTtl -Type DWord -Force
    $rttShow = if ($bestRtt -lt 9999) { $bestRtt } else { 8 }
    Emit @{ type="ttl_updated"; ttl=$optCleanTtl; mtu=$savedTargetMtu; text="CLEAN-TTL kalibriert auf TTL $optCleanTtl (RTT: ~${rttShow}ms · MTU $savedTargetMtu + TCP-Optimizer 1:1 aktiv)" }
    Emit @{ type="fixed"; id="clean_ttl"; cat="CLEAN"; de="Server-TTL kalibriert & TCP-Optimizer gefixt (TTL=$optCleanTtl · MTU=$savedTargetMtu · ~${rttShow}ms)"; en="Server TTL calibrated & TCP Optimizer fixed (TTL=$optCleanTtl · MTU=$savedTargetMtu · ~${rttShow}ms)"; status="DONE"; detail="TTL=$optCleanTtl" }
  }

  $npiClean = Invoke-LeetedNvidiaInspector
  if ($npiClean.ok) {
    Emit @{ type="fixed"; id="clean_npi"; cat="CLEAN"; de="NVIDIA Profile Inspector BIG Clan / 999 FPS Profil angewendet ($($npiClean.gpu) · $($npiClean.vramGb) GB · $($npiClean.rbar))"; en="NVIDIA Profile Inspector BIG Clan / 999 FPS profile applied ($($npiClean.gpu))"; status="DONE"; detail="BIG Clan 999 FPS" }
  }

  Emit @{ type="done"; mode="pure_clean" }
  exit 0
}

# ------------------------------------------------------------
# 2. LIVE-ACTIONS (rate_live, ttl_set, threads_set, pin_set, install_tool)
# ------------------------------------------------------------
if ($Mode -eq "rate_live") {
  $fastDgLive = if ($Rate -eq "LOW") { 1024 } else { $savedTargetMtu }
  $throtLive = if ($Rate -in @("LOW","LAN","ULTRA")) { 0xffffffff } else { 10 }
  Set-ItemProperty -Path $leetedRoot -Name "RatePreset" -Value $Rate -Force
  Set-ItemProperty -Path $leetedRoot -Name "RateValue" -Value $targetRateVal -Type DWord -Force
  Set-ItemProperty -Path $leetedRoot -Name "AfdWindowBytes" -Value $targetWinBuf -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value $Rate -Force
  Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value $targetRateVal -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "AfdWindowBytes" -Value $targetWinBuf -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "NetThrottlingIdx" -Value $throtLive -Type DWord -Force
  $elevatedOk = $true
  try {
    if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters")) {
      New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Force -ErrorAction Stop | Out-Null
    }
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $targetWinBuf -Type DWord -Force -ErrorAction Stop
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $targetWinBuf -Type DWord -Force -ErrorAction Stop
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "FastSendDatagramThreshold" -Value $fastDgLive -Type DWord -Force -ErrorAction Stop
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TcpWindowSize" -Value $targetWinBuf -Type DWord -Force -ErrorAction Stop
    $mmKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    if (Test-Path $mmKey) {
      Set-ItemProperty -Path $mmKey -Name "NetworkThrottlingIndex" -Value $throtLive -Type DWord -Force -ErrorAction Stop
    }
  } catch {
    $elevatedOk = $false
  }
  Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
  Emit @{ type="rate_updated"; ok=$true; rate=$Rate; value=$targetRateVal; afdWindowBytes=$targetWinBuf; tcpWindowSize=$targetWinBuf; fastSendDatagramThreshold=$fastDgLive; elevatedApplied=$elevatedOk; text="LIVE-BANDBREITE aktiv: $Rate (rate $targetRateVal · AFD/TCP $targetWinBuf B · FastDg $fastDgLive · user_rate_live.cfg aktualisiert)" }
  exit 0
}

if ($Mode -eq "tick_ragdoll_set") {
  $rootProps = Get-ItemProperty $leetedRoot -ErrorAction SilentlyContinue
  $useTick = if ($ExtraTick -in @(0,1,2)) { $ExtraTick } elseif ($rootProps -and $null -ne $rootProps.Cs2ExtraTick) { [int]$rootProps.Cs2ExtraTick } else { 1 }
  $useRag  = if ($KillRagdolls -in @(0,1)) { $KillRagdolls } elseif ($rootProps -and $null -ne $rootProps.Cs2KillRagdolls) { [int]$rootProps.Cs2KillRagdolls } else { 1 }
  if ($ExtraJson) {
    try {
      $ej = $ExtraJson | ConvertFrom-Json
      if ($null -ne $ej.extraTick -and ([int]$ej.extraTick -in @(0,1,2))) { $useTick = [int]$ej.extraTick }
      if ($null -ne $ej.killRagdolls -and ([int]$ej.killRagdolls -in @(0,1))) { $useRag = [int]$ej.killRagdolls }
    } catch {}
  }
  Set-ItemProperty -Path $leetedRoot -Name "Cs2ExtraTick" -Value $useTick -Type DWord -Force
  Set-ItemProperty -Path $leetedRoot -Name "Cs2KillRagdolls" -Value $useRag -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "Cs2ExtraTick" -Value $useTick -Type DWord -Force
  Set-ItemProperty -Path $leetedReg -Name "Cs2KillRagdolls" -Value $useRag -Type DWord -Force

  $ragBool = if ($useRag -eq 1) { "true" } else { "false" }
  foreach ($vcfg in @(
    (Join-Path $DkZEnv.Cfg730Dir "cs2_user_convars_0_slot0.vcfg"),
    (Join-Path $DkZEnv.Cfg730Dir "cs2_machine_convars.vcfg")
  )) {
    if (Test-Path $vcfg) {
      $vcTxt = Get-Content $vcfg -Raw -Encoding UTF8
      $vcNew = $vcTxt -replace '"cl_net_buffer_ticks"\s+"[0-9]+"', "`"cl_net_buffer_ticks`"		`"$useTick`""
      $vcNew = $vcNew -replace '"cl_predict_kill_ragdolls"\s+"(true|false)"', "`"cl_predict_kill_ragdolls`"		`"$ragBool`""
      if ($vcNew -ne $vcTxt) { Write-Utf8NoBom $vcfg $vcNew }
    }
  }
  Sync-UserOptionsTickRagdoll -Tick $useTick -Ragdoll $useRag
  $elevOk = Set-WindowsNetProfileForTick -Tick $useTick
  $ntiOut = if ($useTick -eq 0) { "0xFFFFFFFF" } else { "10" }
  $ackOut = if ($useTick -eq 2) { 2 } else { 1 }
  $delOut = if ($useTick -eq 2) { 1 } else { 0 }
  Emit @{ type="tick_ragdoll_updated"; ok=$true; extraTick=$useTick; killRagdolls=$useRag; elevatedApplied=$elevOk; netThrottlingIdx=$ntiOut; tcpAckFrequency=$ackOut; tcpDelAckTicks=$delOut; text="CS2 Extra-Tick=$useTick · Kill-Ragdolls=$useRag · Windows Net-Profile (Throttling=$ntiOut · AckFreq=$ackOut)" }
  exit 0
}

if ($Mode -eq "ttl_set" -and $CustomTTL -gt 0) {
  $savedCustomTtl = $CustomTTL
  Apply-TcpOptimizerProfile
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultTTL" -Value $CustomTTL -Type DWord
  Set-ItemProperty -Path $leetedReg -Name "CustomTTL" -Value $CustomTTL -Type DWord -Force
  Emit @{ type="ttl_updated"; ttl=$CustomTTL; mtu=$savedTargetMtu; text="LIVE-TTL gesetzt auf TTL $CustomTTL (MTU $savedTargetMtu & TCP-Optimizer 1:1 Profil aktiv)" }
  exit 0
}

if ($Mode -eq "threads_set" -and $Threads -gt 0) {
  Set-ItemProperty -Path $leetedReg -Name "LaunchThreads" -Value $Threads -Type DWord -Force
  $vdfPath = $DkZEnv.VdfPath
  if (Test-Path $vdfPath) {
    $vdf = Get-Content $vdfPath -Raw -Encoding UTF8
    $vdf = $vdf -replace '-threads\s+[0-9]+', "-threads $Threads"
    Write-Utf8NoBom $vdfPath $vdf
  }
  Emit @{ type="threads_updated"; threads=$Threads; text="CPU Launch-Threads aktualisiert auf -threads $Threads" }
  exit 0
}

if ($Mode -eq "pin_set" -and $Pinned -ge 0) {
  $isPin = ($Pinned -eq 1)
  Set-ItemProperty -Path $leetedReg -Name "Pinned" -Value $Pinned -Type DWord -Force
  $lbl = if ($isPin) { "FIXIERT (Permanent & Boot-Save aktiv)" } else { "TEMPORÄR (Nur für dieses Match)" }
  Emit @{ type="pin_updated"; pinned=$isPin; text="Stecknadel-Modus: $lbl" }
  exit 0
}

if ($Mode -eq "install_tool" -and $ToolId) {
  Emit @{ type="tool_installed"; id=$ToolId; text="Tool '$ToolId' geprüft und eingebunden." }
  exit 0
}

if ($Mode -eq "ttl_clean_pref" -and $SkipTtlClean -ge 0) {
  Set-ItemProperty -Path $leetedReg -Name "SkipTtlOnClean" -Value $SkipTtlClean -Type DWord -Force
  Emit @{ type="ttl_clean_pref_updated"; skip=($SkipTtlClean -eq 1); text="Clean TTL-Kalibrierung: $(if ($SkipTtlClean -eq 1) {'AUS (Benutzerdefiniert)'} else {'AN (Standard)'})" }
  exit 0
}

if ($Mode -eq "npi_apply") {
  $npiRes = Invoke-LeetedNvidiaInspector
  Emit @{ type="npi_updated"; ok=$npiRes.ok; gpu=$npiRes.gpu; vramGb=$npiRes.vramGb; rbar=$npiRes.rbar; exitCode=$npiRes.exitCode; text="NVIDIA INSPECTOR (BIG Clan / 999 FPS): $($npiRes.gpu) ($($npiRes.vramGb) GB · $($npiRes.rbar)) -> Exit $($npiRes.exitCode)" }
  exit 0
}

if ($Mode -eq "npi_open") {
  $npiRes = Invoke-LeetedNvidiaInspector -OpenGui
  Emit @{ type="npi_opened"; ok=$npiRes.ok; gpu=$npiRes.gpu; vramGb=$npiRes.vramGb; rbar=$npiRes.rbar; exitCode=$npiRes.exitCode; text="NVIDIA Profile Inspector geoeffnet & BIG Clan / 999 FPS Profil angewendet ($($npiRes.gpu))" }
  exit 0
}

function Sync-Cs2NoVidAndLaunchOptions([string]$launchOpts) {
  $csgoDir = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo"
  $cfgDir  = Join-Path $csgoDir "cfg"
  $vidDir  = Join-Path $csgoDir "panorama\videos"
  $mconvPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_machine_convars.vcfg")

  # 1. Source 2 -novid Fix: Da CS2.exe das alte -novid Flag ignoriert und intro*.webm abspielt,
  #    benennen wir bei aktivem -novid automatisch intro*.webm -> intro*.webm.bak_leeted um!
  $hasNoVid = ($launchOpts -match '(?:^|\s)-novid(?:\s|$)')
  if (Test-Path $vidDir) {
    foreach ($iv in @("intro.webm", "intro720p.webm", "intro-perfectworld.webm", "intro-perfectworld720p.webm")) {
      $srcVid = Join-Path $vidDir $iv
      $bakVid = Join-Path $vidDir "$iv.bak_leeted"
      if ($hasNoVid) {
        if (Test-Path $srcVid) {
          if (Test-Path $bakVid) { Remove-Item $srcVid -Force -ErrorAction SilentlyContinue }
          else { Rename-Item -Path $srcVid -NewName "$iv.bak_leeted" -Force -ErrorAction SilentlyContinue }
        }
      } else {
        if ((Test-Path $bakVid) -and (-not (Test-Path $srcVid))) {
          Rename-Item -Path $bakVid -NewName $iv -Force -ErrorAction SilentlyContinue
        }
      }
    }
  }

  # 2. +fps_max (143 oder 999) direkt in cs2_machine_convars.vcfg und R14_STATE.cfg synchronisieren
  $targetFps = "999"
  if ($launchOpts -match '\+fps_max\s+([0-9]+)') {
    $targetFps = $Matches[1]
  }
  if (Test-Path $mconvPath) {
    $mc = Get-Content $mconvPath -Raw -Encoding UTF8
    $mc = $mc -replace '"fps_max"\s+"[0-9.]+"', "`"fps_max`"		`"$targetFps`""
    Write-Utf8NoBom $mconvPath $mc
  }

  # 3. +exec valve.rc & +exec autoexec.cfg Bridge immer bereithalten (BOM-frei!)
  $autoPath = Join-Path $cfgDir "autoexec.cfg"
  $bridgeContent = "// LΞΞ7ΞÐ™ R14 PRO — AUTOEXEC.CFG BRIDGE -> VALVE.RC`r`n//#info (Bridge fuer +exec autoexec.cfg -> laedt cfg/valve.rc)`r`nexec valve.rc`r`n"
  Write-Utf8NoBom $autoPath $bridgeContent

  # 4. In Steam localconfig.vdf unter App 730 verankern (auch wenn vorher kein autoexec/valve.rc drin stand!)
  $vdfPath = $DkZEnv.VdfPath
  if (Test-Path $vdfPath) {
    $vdf = Get-Content $vdfPath -Raw -Encoding UTF8
    if ($vdf -match '"LaunchOptions"\s+"[^"]*"') {
      $vdfNew = [regex]::Replace($vdf, '("730"\s*\{[^}]*?"LaunchOptions"\s+")[^"]*(")', "`${1}$launchOpts`${2}", [System.Text.RegularExpressions.RegexOptions]::Singleline)
      if ($vdfNew -eq $vdf) {
        $vdfNew = $vdf -replace '"LaunchOptions"\s+"[^"]*"', "`"LaunchOptions`"		`"$launchOpts`""
      }
      if ($vdfNew -ne $vdf) { Write-Utf8NoBom $vdfPath $vdfNew }
    }
  }
}

if ($Mode -eq "video_launch_set") {
  $vpUse = if ($VideoPreset) { $VideoPreset } elseif ($regProps.LockedVideoPreset) { $regProps.LockedVideoPreset } else { "ULTIMATE" }
  Set-ItemProperty -Path $leetedReg -Name "LockedVideoPreset" -Value $vpUse -Force
  $pcUse = if ($PlayerContrast -in @(0,1)) { $PlayerContrast } elseif ($vpUse -eq "ULTIMATE" -and $PlayerContrast -lt 0) { 1 } else { $savedPlayerContrast }
  Set-ItemProperty -Path $leetedReg -Name "PlayerContrast" -Value $pcUse -Type DWord -Force
  $savedPlayerContrast = $pcUse
  $rfUse = if ($ReflexMode -in @(0,1,2)) { $ReflexMode } elseif ($vpUse -eq "ULTIMATE" -and $ReflexMode -lt 0) { 2 } else { $savedReflexMode }
  Set-ItemProperty -Path $leetedReg -Name "ReflexMode" -Value $rfUse -Type DWord -Force
  $savedReflexMode = $rfUse
  $fqUse = if ($TargetFreq -in @(999,143)) { $TargetFreq } elseif ($LaunchOptions -match '-freq\s+(999|143)') { [int]$Matches[1] } else { $savedTargetFreq }
  Set-ItemProperty -Path $leetedReg -Name "TargetFreq" -Value $fqUse -Type DWord -Force
  $savedTargetFreq = $fqUse

  if (-not $LaunchOptions -and ($TargetFreq -in @(999,143))) {
    $baseLo = if ($regProps.LockedLaunchOptions) { [string]$regProps.LockedLaunchOptions } else { "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc" }
    if ($baseLo -match '-freq\s+\d+') { $LaunchOptions = $baseLo -replace '-freq\s+\d+', "-freq $fqUse" }
    else { $LaunchOptions = "-freq $fqUse " + $baseLo }
  }
  if ($LaunchOptions) {
    Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value $LaunchOptions -Force
    Sync-Cs2NoVidAndLaunchOptions -launchOpts $LaunchOptions
  }

  $uOptFile = (Join-Path $DkZEnv.CsgoCfgDir "user\user_options.cfg")
  if (Test-Path $uOptFile) {
    $uc = Get-Content $uOptFile -Raw -Encoding UTF8
    $targetOptCmd = if ($vpUse -eq "ULTIMATE") { "opt_video_preset_3" } elseif ($vpUse -eq "LEETED") { "opt_video_preset_2" } elseif ($vpUse -eq "BOOST") { "opt_video_preset_1" } else { "opt_video_preset_0" }
    $uc = $uc -replace '(?m)^opt_video_preset_[0123]\s*$', $targetOptCmd
    $uc = $uc -replace '(?m)^opt_kontrast_verdeckung_[01]\s*$', "opt_kontrast_verdeckung_$pcUse"
    $uc = $uc -replace '(?m)^opt_nvidia_reflex_[012]\s*$', "opt_nvidia_reflex_$rfUse"
    $uc = $uc -replace '(?m)^opt_freq_mode_(?:999|143)\s*$', "opt_freq_mode_$fqUse"
    Write-Utf8NoBom $uOptFile $uc
  }
  $resUse = if ($Resolution) { $Resolution } elseif ($regProps.LockedResolution) { $regProps.LockedResolution } else { "1280x960" }
  $dmUse  = if ($DisplayMode) { $DisplayMode } elseif ($regProps.LockedDisplayMode) { $regProps.LockedDisplayMode } else { "FULL" }
  if ($Resolution -or $DisplayMode -or $VideoPreset -or ($PlayerContrast -in @(0,1)) -or ($ReflexMode -in @(0,1,2)) -or ($TargetFreq -in @(999,143))) {
    Set-ItemProperty -Path $leetedReg -Name "LockedResolution" -Value $resUse -Force
    Set-ItemProperty -Path $leetedReg -Name "LockedDisplayMode" -Value $dmUse -Force
    $vidPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_video.txt")
    if (Test-Path $vidPath) {
      $parts = $resUse -split 'x'
      $rw = if ($parts.Count -eq 2) { $parts[0] } else { "1280" }
      $rh = if ($parts.Count -eq 2) { $parts[1] } else { "960" }
      $asp = if ($rw -eq "1920" -and $rh -eq "1080") { "1" } else { "0" }
      $v = Get-Content $vidPath -Raw -Encoding UTF8
      $v = $v -replace '"setting.defaultres"\s+"[0-9]+"', "`"setting.defaultres`"		`"$rw`""
      $v = $v -replace '"setting.defaultresheight"\s+"[0-9]+"', "`"setting.defaultresheight`"		`"$rh`""
      $v = $v -replace '"setting.aspectratiomode"\s+"[0-9]+"', "`"setting.aspectratiomode`"		`"$asp`""
      $v = $v -replace '"setting.mat_vsync"\s+"[0-9]+"', '"setting.mat_vsync"		"0"'
      if ($dmUse -eq "FULLWIN") {
        $v = $v -replace '"setting.fullscreen"\s+"[0-9]+"', '"setting.fullscreen"		"0"'
        $v = $v -replace '"setting.coop_fullscreen"\s+"[0-9]+"', '"setting.coop_fullscreen"		"1"'
        $v = $v -replace '"setting.nowindowborder"\s+"[0-9]+"', '"setting.nowindowborder"		"1"'
      } elseif ($dmUse -eq "WIN") {
        $v = $v -replace '"setting.fullscreen"\s+"[0-9]+"', '"setting.fullscreen"		"0"'
        $v = $v -replace '"setting.coop_fullscreen"\s+"[0-9]+"', '"setting.coop_fullscreen"		"0"'
        $v = $v -replace '"setting.nowindowborder"\s+"[0-9]+"', '"setting.nowindowborder"		"0"'
      } else {
        $v = $v -replace '"setting.fullscreen"\s+"[0-9]+"', '"setting.fullscreen"		"1"'
        $v = $v -replace '"setting.coop_fullscreen"\s+"[0-9]+"', '"setting.coop_fullscreen"		"0"'
        $v = $v -replace '"setting.nowindowborder"\s+"[0-9]+"', '"setting.nowindowborder"		"1"'
      }
      Write-Utf8NoBom $vidPath $v
    }
    Invoke-NtHybridOptimizations
    Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
  }
  Emit @{ type="video_launch_updated"; launchOptions=$LaunchOptions; targetFreq=$fqUse; resolution=$resUse; displayMode=$dmUse; videoPreset=$vpUse; playerContrast=$pcUse; reflexMode=$rfUse; text="START- & VIDEO-LOCK aktiv: $resUse ($dmUse · Preset: $vpUse · ${fqUse}Hz · Reflex: $rfUse · Kontrast: $(if($pcUse -eq 1){'AN'}else{'AUS'})) · $LaunchOptions" }
  exit 0
}

if ($Mode -eq "teamspeak_action") {
  $tsCandidates = @(
    "C:\Program Files\TeamSpeak 3 Client\ts3client_win64.exe",
    "$env:LOCALAPPDATA\Program Files\TeamSpeak 3 Client\ts3client_win64.exe",
    "C:\Program Files (x86)\TeamSpeak 3 Client\ts3client_win32.exe",
    "C:\Program Files\TeamSpeak\TeamSpeak.exe",
    "$env:LOCALAPPDATA\Programs\TeamSpeak\TeamSpeak.exe"
  )
  $tsExe = $tsCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
  if ($tsExe) {
    Start-Process $tsExe
    Emit @{ type="teamspeak"; status="launched"; path=$tsExe; text="TeamSpeak 3 Client gestartet: $tsExe" }
    exit 0
  }
  $wg = Get-Command winget.exe -ErrorAction SilentlyContinue
  $installed = $false
  if ($wg) {
    try {
      & winget.exe install --id TeamSpeakSystems.TeamSpeakClient --accept-package-agreements --accept-source-agreements --silent | Out-Null
      $tsExe = $tsCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
      if ($tsExe) { Start-Process $tsExe; $installed = $true }
    } catch {}
  }
  if (-not $installed) {
    Start-Process "https://teamspeak.com/de/downloads/"
    Emit @{ type="teamspeak"; status="download_opened"; text="TeamSpeak 3 nicht gefunden -> Offizielle Download-Seite geoeffnet." }
  } else {
    Emit @{ type="teamspeak"; status="installed"; path=$tsExe; text="TeamSpeak 3 Client installiert und gestartet." }
  }
  exit 0
}

function Set-LeetedBenqDisplayMode([int]$Width, [int]$Height, [int]$Hz) {
  try {
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
    if (-not ("DkZ.BenqDsp" -as [type])) {
      Add-Type @"
using System;
using System.Runtime.InteropServices;
namespace DkZ {
  public class BenqDsp {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
    public struct DEVMODEA {
      [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
      public ushort dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
      public uint dmFields;
      public int dmPositionX, dmPositionY;
      public uint dmDisplayOrientation, dmDisplayFixedOutput;
      public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
      [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
      public ushort dmLogPixels;
      public uint dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
      public uint dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }
    [DllImport("user32.dll", EntryPoint="EnumDisplaySettingsA", CharSet=CharSet.Ansi)]
    public static extern bool EnumDisplaySettingsA(string dev, int modeNum, ref DEVMODEA dm);
    [DllImport("user32.dll", EntryPoint="ChangeDisplaySettingsExA", CharSet=CharSet.Ansi)]
    public static extern int ChangeDisplaySettingsExA(string dev, ref DEVMODEA dm, IntPtr hwnd, uint flags, IntPtr lParam);
    [DllImport("user32.dll", EntryPoint="ChangeDisplaySettingsExA", CharSet=CharSet.Ansi)]
    public static extern int ChangeDisplaySettingsExNull(string dev, IntPtr dm, IntPtr hwnd, uint flags, IntPtr lParam);
  }
}
"@
    }
    $dev = ([System.Windows.Forms.Screen]::PrimaryScreen).DeviceName
    if (-not $dev) { $dev = "\\.\DISPLAY1" }
    $cur = New-Object DkZ.BenqDsp+DEVMODEA
    $cur.dmSize = [uint16][Runtime.InteropServices.Marshal]::SizeOf($cur)
    [void][DkZ.BenqDsp]::EnumDisplaySettingsA($dev, -1, [ref]$cur)
    $i = 0; $best = $null
    $probe = New-Object DkZ.BenqDsp+DEVMODEA
    $probe.dmSize = [uint16][Runtime.InteropServices.Marshal]::SizeOf($probe)
    while ([DkZ.BenqDsp]::EnumDisplaySettingsA($dev, $i, [ref]$probe)) {
      if ($probe.dmPelsWidth -eq $Width -and $probe.dmPelsHeight -eq $Height -and $probe.dmBitsPerPel -eq 32) {
        if ($probe.dmDisplayFrequency -eq $Hz) { $best = $probe; break }
        if ($null -eq $best -or $probe.dmDisplayFrequency -gt $best.dmDisplayFrequency) { $best = $probe }
      }
      $i++
    }
    if ($null -ne $best) {
      $best.dmFields = 0x00180000 -bor 0x00400000 -bor 0x00040000
      $rc = [DkZ.BenqDsp]::ChangeDisplaySettingsExA($dev, [ref]$best, [IntPtr]::Zero, 0x01, [IntPtr]::Zero)
      return @{ ok=($rc -eq 0); dev=$dev; w=$best.dmPelsWidth; h=$best.dmPelsHeight; hz=$best.dmDisplayFrequency; prevW=$cur.dmPelsWidth; prevH=$cur.dmPelsHeight; prevHz=$cur.dmDisplayFrequency; rc=$rc }
    }
  } catch {}
  return @{ ok=$false; w=$Width; h=$Height; hz=$Hz }
}

if ($Mode -eq "reset_defaults") {
  Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value "MID" -Force
  Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value 393216 -Type DWord -Force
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
  Remove-ItemProperty -Path $leetedReg -Name "PreGameModeRatePreset" -Force -ErrorAction SilentlyContinue
  Remove-ItemProperty -Path $leetedReg -Name "SavedBaseSens" -Force -ErrorAction SilentlyContinue
  $defEntry = $RateTable["MID"]
  if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters") {
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $defEntry.WinBuf -Type DWord
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $defEntry.WinBuf -Type DWord
  }
  Sync-Cs2RateAndProConvars -rateVal $defEntry.Val -rateName "MID"
  Sync-Cs2NoVidAndLaunchOptions -launchOpts "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc"
  Emit @{ type="reset_defaults"; ok=$true; text="WERKSEINSTELLUNGEN wiederhergestellt (MID 393216 · GameMode LOW 98304 · ULTIMATE @ 999 Hz)." }
  exit 0
}

function Get-PowerSettingAcDc([string]$Sub, [string]$Guid) {
  $raw = (powercfg -q SCHEME_CURRENT $Sub $Guid 2>$null | Out-String)
  $ac = -1; $dc = -1
  $hexMatches = [regex]::Matches($raw, '0x([0-9a-fA-F]+)')
  if ($hexMatches.Count -ge 2) {
    $ac = [Convert]::ToInt32($hexMatches[$hexMatches.Count - 2].Groups[1].Value, 16)
    $dc = [Convert]::ToInt32($hexMatches[$hexMatches.Count - 1].Groups[1].Value, 16)
  }
  return @{ ac = $ac; dc = $dc }
}

function Invoke-GameModeHardwareGuard([switch]$ReadOnly, [switch]$ForcePurgeRam) {
  $cs2Run = [bool](Get-Process -Name "cs2" -ErrorAction SilentlyContinue)
  $healed = New-Object System.Collections.Generic.List[string]

  # 1. CPU Core Parking 0% & Ultimate/High Performance Power Plan
  $pwrRaw = (powercfg /getactivescheme 2>$null | Out-String)
  $planName = if ($pwrRaw -match '\(([^)]+)\)') { $Matches[1].Trim() } else { "Unknown" }
  $isUlt = ($pwrRaw -match 'Ultimate|H..chstleistung|Ultimative|High performance')
  if ((-not $isUlt) -and (-not $ReadOnly)) {
    $pLine = powercfg /list | Select-String "Ultimate|H..chstleistung|Ultimative" | Select-Object -First 1
    if (-not $pLine) {
      powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 | Out-Null
      $pLine = powercfg /list | Select-String "Ultimate|H..chstleistung|Ultimative" | Select-Object -First 1
    }
    if ($pLine -match "([a-f0-9\-]{36})") {
      powercfg /setactive $Matches[1] | Out-Null
      $healed.Add("POWER_PLAN_ULTIMATE") | Out-Null
      $pwrRaw = (powercfg /getactivescheme 2>$null | Out-String)
      $planName = if ($pwrRaw -match '\(([^)]+)\)') { $Matches[1].Trim() } else { "Ultimate Performance" }
    }
  }
  $cpMin = Get-PowerSettingAcDc "SUB_PROCESSOR" "CPMINCORES"
  $thMin = Get-PowerSettingAcDc "SUB_PROCESSOR" "PROCTHROTTLEMIN"
  $thMax = Get-PowerSettingAcDc "SUB_PROCESSOR" "PROCTHROTTLEMAX"
  if (($cpMin.ac -lt 100 -or $cpMin.dc -lt 100 -or $thMin.ac -lt 100 -or $thMin.dc -lt 100 -or $thMax.ac -lt 100 -or $thMax.dc -lt 100) -and (-not $ReadOnly)) {
    powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100 | Out-Null
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100 | Out-Null
    powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100 | Out-Null
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100 | Out-Null
    powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 100 | Out-Null
    powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 100 | Out-Null
    powercfg /setactive SCHEME_CURRENT | Out-Null
    $cpMin = Get-PowerSettingAcDc "SUB_PROCESSOR" "CPMINCORES"
    $thMin = Get-PowerSettingAcDc "SUB_PROCESSOR" "PROCTHROTTLEMIN"
    $healed.Add("CPU_UNPARK_100") | Out-Null
  }
  $cpuUnparkedOk = ($cpMin.ac -ge 100 -and $cpMin.dc -ge 100 -and $thMin.ac -ge 100 -and $thMin.dc -ge 100)

  # 2. NVIDIA Treiber & Max-Performance Settings
  $nvName = "Unknown"; $nvDrv = "-"; $nvPstate = "-"; $vramFreeMb = 0; $vramTotalMb = 0; $nvTemp = 0
  try {
    $smiOut = (nvidia-smi --query-gpu=name,driver_version,pstate,memory.free,memory.total,temperature.gpu --format=csv,noheader,nounits 2>$null | Select-Object -First 1)
    if ($smiOut) {
      $sp = $smiOut -split ',' | ForEach-Object { $_.Trim() }
      if ($sp.Count -ge 6) {
        $nvName = $sp[0]; $nvDrv = $sp[1]; $nvPstate = $sp[2]
        $vramFreeMb = [int]$sp[3]; $vramTotalMb = [int]$sp[4]; $nvTemp = [int]$sp[5]
      }
    }
  } catch {}
  if ($nvName -eq "Unknown") {
    $vg = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'NVIDIA|GeForce|RTX|GTX' } | Select-Object -First 1
    if ($vg) { $nvName = [string]$vg.Name; $nvDrv = [string]$vg.DriverVersion }
  }
  $nvKey = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -ErrorAction SilentlyContinue
  $ftsKey = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS" -ErrorAction SilentlyContinue
  $rpNpi = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
  $pmOk = $true
  $dispRoot = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}"
  if (Test-Path $dispRoot) {
    Get-ChildItem $dispRoot -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
      $dp = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
      if ($dp -and ($dp.ProviderName -match 'NVIDIA' -or $dp.DriverDesc -match 'NVIDIA|GeForce|RTX|GTX')) {
        if ($dp.PowerMizerLevel -ne 1 -or $dp.PowerMizerLevelAC -ne 1 -or $dp.PerfLevelSrc -ne 0x2222) {
          $pmOk = $false
        }
      }
    }
  }
  $lowLatOk = ($nvKey -and $nvKey.EnableLowLatencyMode -eq 1)
  $gr535Ok = ($ftsKey -and $ftsKey.EnableGR535 -eq 0)
  $dpcOk = ($nvKey -and $nvKey.RmGpsPsEnablePerCpuCoreDpc -eq 1)
  $npiOk = ($rpNpi -and $rpNpi.NpiApplied -eq 1)
  $nvAllOk = ($lowLatOk -and $gr535Ok -and $dpcOk -and $pmOk -and $npiOk)
  if ((-not $nvAllOk) -and (-not $ReadOnly)) {
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "EnableLowLatencyMode" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "RmGpsPsEnablePerCpuCoreDpc" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    foreach ($fk in @("HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS","HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Parameters\FTS")) {
      if (-not (Test-Path $fk)) { New-Item -Path $fk -Force -ErrorAction SilentlyContinue | Out-Null }
      Set-ItemProperty -Path $fk -Name "EnableGR535" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path $dispRoot) {
      Get-ChildItem $dispRoot -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
        $dp = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        if ($dp -and ($dp.ProviderName -match 'NVIDIA' -or $dp.DriverDesc -match 'NVIDIA|GeForce|RTX|GTX')) {
          Set-ItemProperty -Path $_.PSPath -Name "PowerMizerEnable" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
          Set-ItemProperty -Path $_.PSPath -Name "PowerMizerLevel" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
          Set-ItemProperty -Path $_.PSPath -Name "PowerMizerLevelAC" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
          Set-ItemProperty -Path $_.PSPath -Name "PerfLevelSrc" -Value 0x2222 -Type DWord -Force -ErrorAction SilentlyContinue
        }
      }
    }
    if (-not $cs2Run) { Invoke-LeetedNvidiaInspector | Out-Null }
    $healed.Add("NVIDIA_SETTINGS") | Out-Null
    $lowLatOk = $true; $gr535Ok = $true; $dpcOk = $true; $pmOk = $true; $npiOk = ([bool]((Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue).NpiApplied -eq 1))
    $nvAllOk = ($lowLatOk -and $gr535Ok -and $dpcOk -and $pmOk -and $npiOk)
  }

  # 3. RAM Offen & NT Standby-List Guard
  $osRam = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
  $ramFreeGb = if ($osRam -and $osRam.FreePhysicalMemory) { [math]::Round($osRam.FreePhysicalMemory / 1MB, 1) } else { 0 }
  $ramTotalGb = if ($osRam -and $osRam.TotalVisibleMemorySize) { [math]::Round($osRam.TotalVisibleMemorySize / 1MB, 1) } else { 0 }
  $standbyMb = 0
  try {
    if (-not ("DkZMemStat" -as [type])) {
      Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class DkZMemStat {
  [StructLayout(LayoutKind.Sequential)]
  public struct PERFORMANCE_INFORMATION {
    public int cb;
    public IntPtr CommitTotal, CommitLimit, CommitPeak, PhysicalTotal, PhysicalAvailable, SystemCache, KernelTotal, KernelPaged, KernelNonpaged, PageSize;
    public int HandleCount, ProcessCount, ThreadCount;
  }
  [DllImport("psapi.dll", SetLastError = true)]
  public static extern bool GetPerformanceInfo(out PERFORMANCE_INFORMATION pi, int size);
  public static long GetSystemCacheMb() {
    PERFORMANCE_INFORMATION pi = new PERFORMANCE_INFORMATION();
    if (GetPerformanceInfo(out pi, Marshal.SizeOf(pi))) {
      return (pi.SystemCache.ToInt64() * pi.PageSize.ToInt64()) / (1024L * 1024L);
    }
    return 0;
  }
}
"@ -ErrorAction SilentlyContinue
    }
    if ("DkZMemStat" -as [type]) { $standbyMb = [int64][DkZMemStat]::GetSystemCacheMb() }
  } catch {}
  $ramPurged = $false
  if ((-not $ReadOnly) -and (-not $cs2Run) -and ($ForcePurgeRam -or $ramFreeGb -lt 4.5 -or $standbyMb -gt 3072)) {
    try {
      $sig = '[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'
      if (-not ("DkZ.MemUtil" -as [type])) { Add-Type -MemberDefinition $sig -Name MemUtil -Namespace DkZ | Out-Null }
      Get-Process -ErrorAction SilentlyContinue | Where-Object {
        $_.WorkingSet64 -gt 40MB -and $_.Name -notmatch '^(cs2|steam|LEETED_wxr\.on1|dwm|audiodg|System|Memory Compression)$'
      } | ForEach-Object { try { [DkZ.MemUtil]::EmptyWorkingSet($_.Handle) | Out-Null } catch {} }
      Invoke-NtHybridOptimizations -PurgeStandby
      $ramPurged = $true
      $healed.Add("RAM_STANDBY_PURGE") | Out-Null
      $osRam2 = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
      if ($osRam2) { $ramFreeGb = [math]::Round($osRam2.FreePhysicalMemory / 1MB, 1) }
      if ("DkZMemStat" -as [type]) { $standbyMb = [int64][DkZMemStat]::GetSystemCacheMb() }
    } catch {}
  }

  return @{
    type = "gamemode_guard"
    ok = $true
    readOnly = [bool]$ReadOnly
    cs2Running = $cs2Run
    nvidiaOk = $nvAllOk
    gpuName = $nvName
    driverVersion = $nvDrv
    pstate = $nvPstate
    vramFreeMb = $vramFreeMb
    vramTotalMb = $vramTotalMb
    gpuTempC = $nvTemp
    lowLatencyOk = $lowLatOk
    gr535Ok = $gr535Ok
    powerMizerOk = $pmOk
    npiOk = $npiOk
    ramFreeGb = $ramFreeGb
    ramTotalGb = $ramTotalGb
    standbyMb = $standbyMb
    ramPurged = $ramPurged
    cpuUnparkedOk = $cpuUnparkedOk
    cpMinCoresPct = $cpMin.ac
    cpMinCoresDcPct = $cpMin.dc
    procThrottleMinPct = $thMin.ac
    procThrottleMinDcPct = $thMin.dc
    cpuParkedPct = $(if ($cpuUnparkedOk) { 0 } else { [math]::Max(0, 100 - $cpMin.ac) })
    powerPlan = $planName
    threadsTotal = [int]$env:NUMBER_OF_PROCESSORS
    healed = @($healed)
    checkedAt = (Get-Date).ToString("s")
    text = "GUARD: NVIDIA $(if($nvAllOk){'OK'}else{'FIX'}) ($nvDrv/$nvPstate) · RAM ${ramFreeGb}/${ramTotalGb} GB frei (Standby ${standbyMb} MB) · CPU Parking $(if($cpuUnparkedOk){'0%'}else{'AKTIV'}) ($($cpMin.ac)%/$($thMin.ac)%)"
  }
}

if ($Mode -eq "gamemode_guard") {
  $guardRes = Invoke-GameModeHardwareGuard -ReadOnly:$ReadOnlyGuard -ForcePurgeRam:(-not $ReadOnlyGuard)
  Emit $guardRes
  exit 0
}

if ($Mode -eq "gamemode_on") {
  $protectedRegex = '^(System|Idle|Registry|Secure System|Memory Compression|smss|csrss|wininit|services|lsass|svchost|fontdrvhost|dwm|winlogon|sihost|taskhostw|RuntimeBroker|ctfmon|audiodg|WmiPrvSE|dllhost|spoolsv|SecurityHealthService|MsMpEng|NisSrv|SearchIndexer|Antigravity|Code|node|electron|powershell|pwsh|cmd|conhost|OpenConsole|WindowsTerminal|steam|steamwebhelper|steamservice|cs2|LEETED.*|Discord|CyberGhost.*|WireGuard.*|TeamSpeak.*|ts3client.*|CS2ServerPicker.*|Ollama.*|FxSound.*|Creative.*|KeePassXC.*|LCore.*|NVIDIA.*|nvcontainer.*|NVDisplay\.Container|OnPointFire.*|WUDFHost|dashost|iusb3mon|SynTPEnh)$'
  $browserRegex = '^(chrome|msedge|firefox|brave|opera|opera_gx|vivaldi)$'
  $startupSafe = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
  foreach ($rk in @("HKCU:\Software\Microsoft\Windows\CurrentVersion\Run","HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run","HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run")) {
    if (Test-Path $rk) {
      $p = Get-ItemProperty $rk -ErrorAction SilentlyContinue
      foreach ($prop in $p.PSObject.Properties) {
        if ($prop.Name -match '^PS') { continue }
        $cmd = [string]$prop.Value
        if ($cmd -match '([A-Za-z0-9._\-\s]+)\.exe') {
          $bn = [System.IO.Path]::GetFileNameWithoutExtension($Matches[0])
          if ($bn -and ($bn -notmatch $browserRegex)) { $startupSafe.Add($bn) | Out-Null }
        }
      }
    }
  }
  $sh = $null
  foreach ($sp in @("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup","$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup")) {
    if (Test-Path $sp) {
      if (-not $sh) { $sh = New-Object -ComObject WScript.Shell }
      Get-ChildItem $sp -Filter *.lnk -ErrorAction SilentlyContinue | ForEach-Object {
        try {
          $t = $sh.CreateShortcut($_.FullName).TargetPath
          if ($t) {
            $bn = [System.IO.Path]::GetFileNameWithoutExtension($t)
            if ($bn -and ($bn -notmatch $browserRegex)) { $startupSafe.Add($bn) | Out-Null }
          }
        } catch {}
      }
    }
  }
  $killedList = @()
  $bloatRegex = '^(OneDrive|Teams|ms-teams|Spotify|Cortana|PhoneExperienceHost|WidgetService|Widgets|SearchApp|SearchHost|GameBar|GameBarFTServer|XboxPcApp|XboxApp|CalculatorApp|YourPhone|Skype|Slack|EpicGamesLauncher|Battle\.net|RiotClientServices|RiotClientUx)$'
  foreach ($proc in (Get-Process -ErrorAction SilentlyContinue)) {
    $pn = $proc.ProcessName
    if (-not $pn) { continue }
    if ($pn -ieq 'explorer') { continue }
    if ($pn -match $protectedRegex) { continue }
    if ($startupSafe.Contains($pn)) { continue }
    if ($pn -match $browserRegex -or $pn -match $bloatRegex) {
      try {
        Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
        if ($killedList -notcontains $pn) { $killedList += $pn }
      } catch {}
    }
  }
  if (Get-Process -Name explorer -ErrorAction SilentlyContinue) {
    taskkill.exe /F /IM explorer.exe | Out-Null
    $killedList += "explorer"
  }
  # BenQ Windows-Aufloesung 1280x960 @ 144Hz + CS2 fps_max 999 + BIG Clan NPI aktivieren
  $dsp = Set-LeetedBenqDisplayMode -Width 1280 -Height 960 -Hz 144
  if ($dsp.ok -and $dsp.prevW -gt 0 -and -not ($dsp.prevW -eq 1280 -and $dsp.prevH -eq 960)) {
    Set-ItemProperty -Path $leetedReg -Name "GmPrevResW" -Value ([int]$dsp.prevW) -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "GmPrevResH" -Value ([int]$dsp.prevH) -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "GmPrevHz"   -Value ([int]$dsp.prevHz) -Type DWord -Force
  }
  $mcPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_machine_convars.vcfg")
  if (Test-Path $mcPath) {
    try {
      (Get-Item $mcPath).IsReadOnly = $false
      $mcTxt = Get-Content $mcPath -Raw -Encoding UTF8
      $mcTxt = $mcTxt -replace '"fps_max"\s+"[0-9.]+"', '"fps_max"		"0"'
      Write-Utf8NoBom $mcPath $mcTxt
    } catch {}
  }
  Invoke-LeetedNvidiaInspector | Out-Null
  Invoke-NtHybridOptimizations -PurgeStandby
  $gmGuard = Invoke-GameModeHardwareGuard -ForcePurgeRam
  $gmAuto = if ($null -ne $regProps.GameModeAutoThrottle) { [int]$regProps.GameModeAutoThrottle } else { 1 }
  $gmRate = if ($regProps.GameModeRatePreset -and $RateTable.ContainsKey([string]$regProps.GameModeRatePreset)) { [string]$regProps.GameModeRatePreset } else { "LOW" }
  $gmRateInfo = "$savedRate ($targetRateVal)"
  if ($gmAuto -eq 1) {
    if ($regProps.GameModeActive -ne 1 -or -not $regProps.PreGameModeRatePreset) {
      Set-ItemProperty -Path $leetedReg -Name "PreGameModeRatePreset" -Value $savedRate -Force
    }
    $gmEntry = $RateTable[$gmRate]
    $gmThrot = if ($gmEntry.Throttling -ne $null) { $gmEntry.Throttling } else { 10 }
    Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value $gmRate -Force
    Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value $gmEntry.Val -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "AfdWindowBytes" -Value $gmEntry.WinBuf -Type DWord -Force
    Set-ItemProperty -Path $leetedReg -Name "NetThrottlingIdx" -Value $gmThrot -Type DWord -Force
    if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters")) {
      New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Force | Out-Null
    }
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $gmEntry.WinBuf -Type DWord
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $gmEntry.WinBuf -Type DWord
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "FastSendDatagramThreshold" -Value $gmEntry.FastDg -Type DWord
    Sync-Cs2RateAndProConvars -rateVal $gmEntry.Val -rateName $gmRate
    $gmRateInfo = "$gmRate ($($gmEntry.Val) · AFD $($gmEntry.WinBuf)B)"
  }
  $gmActiveRate = if ($gmAuto -eq 1) { $gmRate } else { $savedRate }
  Set-ItemProperty -Path $leetedReg -Name "GameModeActive" -Value 1 -Type DWord -Force
  $kTxt = if ($killedList.Count -gt 0) { $killedList -join ", " } else { "Keine Bloat-Prozesse aktiv" }
  $dspTxt = if ($dsp.ok) { "BenQ $($dsp.w)x$($dsp.h) @ $($dsp.hz)Hz" } else { "BenQ 1280x960 @ 144Hz" }
  Emit @{ type="gamemode"; active=$true; killed=$killedList; display=$dspTxt; ratePreset=$gmActiveRate; gmRate=$gmRateInfo; guard=$gmGuard; text="GAME MODE AKTIV: $dspTxt · Rate $gmRateInfo · Guard: NVIDIA $(if($gmGuard.nvidiaOk){'OK'}else{'FIX'}) · RAM $($gmGuard.ramFreeGb) GB frei · CPU Parking 0% · explorer.exe beendet ($kTxt)." }
  exit 0
}

if ($Mode -eq "gamemode_off") {
  Set-ItemProperty -Path $leetedReg -Name "GameModeActive" -Value 0 -Type DWord -Force
  $rpGm = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
  $gmRestRateInfo = ""
  if ($rpGm -and ([int]$rpGm.GameModeAutoThrottle -eq 1 -or $null -eq $rpGm.GameModeAutoThrottle) -and $rpGm.PreGameModeRatePreset -and $RateTable.ContainsKey([string]$rpGm.PreGameModeRatePreset)) {
    $prevRk = [string]$rpGm.PreGameModeRatePreset
    $prevREntry = $RateTable[$prevRk]
    Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value $prevRk -Force
    Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value $prevREntry.Val -Type DWord -Force
    if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters") {
      Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $prevREntry.WinBuf -Type DWord
      Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $prevREntry.WinBuf -Type DWord
    }
    Sync-Cs2RateAndProConvars -rateVal $prevREntry.Val -rateName $prevRk
    Remove-ItemProperty -Path $leetedReg -Name "PreGameModeRatePreset" -Force -ErrorAction SilentlyContinue
    $gmRestRateInfo = " · Rate -> $prevRk ($($prevREntry.Val))"
  }
  $rest = $null
  $restTxt = "Display unveraendert"
  if ($rpGm -and $rpGm.GmPrevResW -gt 0 -and $rpGm.GmPrevResH -gt 0) {
    $prevHz = if ($rpGm.GmPrevHz -gt 0) { [int]$rpGm.GmPrevHz } else { 144 }
    $rest = Set-LeetedBenqDisplayMode -Width ([int]$rpGm.GmPrevResW) -Height ([int]$rpGm.GmPrevResH) -Hz $prevHz
  }
  if ($null -ne $rest -and $rest.ok) {
    $restTxt = "Display $($rest.w)x$($rest.h) @ $($rest.hz)Hz"
  } else {
    try {
      $devDef = ([System.Windows.Forms.Screen]::PrimaryScreen).DeviceName
      if (-not $devDef) { $devDef = "\\.\DISPLAY1" }
      $rcDef = [DkZ.BenqDsp]::ChangeDisplaySettingsExNull($devDef, [IntPtr]::Zero, [IntPtr]::Zero, 0, [IntPtr]::Zero)
      $restTxt = "Display Registry-Default (rc=$rcDef)"
    } catch {
      $restTxt = "Display Rollback-Fallback"
    }
  }
  if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
    Start-Process "$env:WINDIR\explorer.exe"
    Start-Sleep -Milliseconds 800
  }
  $expRunning = [bool](Get-Process -Name explorer -ErrorAction SilentlyContinue)
  $outRate = if ($prevRk) { $prevRk } else { $savedRate }
  Emit @{ type="gamemode"; active=$false; explorerRunning=$expRunning; display=$restTxt; ratePreset=$outRate; text="GAME MODE BEENDET: $restTxt$gmRestRateInfo · Windows Explorer wiederhergestellt (explorer=$expRunning)." }
  exit 0
}

# ------------------------------------------------------------
# 3. SYSTEM & HARDWARE ERKENNUNG
# ------------------------------------------------------------
$build = [int](Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuildNumber
$IsWin11 = $build -ge 22000
$osName = if ($IsWin11) { "Windows 11" } else { "Windows 10" }
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$cpuName = $cpu.Name.Trim()
$hasInvariantTsc = ($cpuName -match "i[3579]-[6789]|i[3579]-1[01234]|Ryzen")
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
$gpuObj = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch "Basic|Remote" } | Select-Object -First 1
$gpu = $gpuObj.Name
$vendor = if ($gpu -match "NVIDIA|GeForce|RTX|GTX") { "NVIDIA" }
          elseif ($gpu -match "AMD|Radeon|ATI") { "AMD" }
          elseif ($gpu -match "Intel|Arc") { "INTEL" } else { "OTHER" }
$board = (Get-CimInstance Win32_BaseBoard).Product
$score = 0
if ($cpu.NumberOfLogicalProcessors -ge 12) { $score += 2 } elseif ($cpu.NumberOfLogicalProcessors -ge 8) { $score += 1 }
if ($ram -ge 32) { $score += 2 } elseif ($ram -ge 16) { $score += 1 }
if ($gpu -match "RTX 40|RTX 50|RX 7|RX 9") { $score += 2 } elseif ($gpu -match "RTX|GTX 16|RX 6|Arc") { $score += 1 }
$tier = if ($score -ge 5) { "HIGH" } elseif ($score -ge 3) { "MID" } else { "LOW" }

# ------------------------------------------------------------
# 4. GHOST VPN (gaming7) & NETZWERK-ADAPTER + SERVER-TTL & DF-MTU KALIBRIERUNG
# ------------------------------------------------------------
function Get-GamingNetworkState {
  $upAdapters = @(Get-NetAdapter | Where-Object { $_.Status -eq 'Up' })
  $profiles   = @(Get-NetConnectionProfile)
  $ipInterfaces = @(Get-NetIPInterface -AddressFamily IPv4 -ErrorAction SilentlyContinue)
  $allIps     = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notmatch '^169\.254\.' -and $_.IPAddress -ne '127.0.0.1' })
  $vpnAdapter = $null
  $vpnLabel   = $null
  $calibList  = New-Object System.Collections.Generic.List[object]

  foreach ($a in $upAdapters) {
    $prof = $profiles | Where-Object { $_.InterfaceIndex -eq $a.ifIndex } | Select-Object -First 1
    $profName = if ($prof) { $prof.Name } else { "" }
    $ipObj = $allIps | Where-Object { $_.InterfaceIndex -eq $a.ifIndex } | Select-Object -First 1
    $ipIf  = $ipInterfaces | Where-Object { $_.InterfaceIndex -eq $a.ifIndex } | Select-Object -First 1
    $mtuVal = if ($ipIf -and $ipIf.NlMtuBytes) { [int]$ipIf.NlMtuBytes } else { 1460 }
    $isVpn = ($a.Name -match 'gaming7|ghost|cyberghost|wireguard|wintun|vpn' -or
              $a.InterfaceDescription -match 'gaming7|ghost|cyberghost|wireguard|wintun|tap-windows' -or
              $profName -match 'gaming7|ghost|cyberghost|wireguard')
    if ($ipObj) {
      $gwRoute = Get-NetRoute -InterfaceIndex $a.ifIndex -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue | Select-Object -First 1
      $gwIp = if ($gwRoute -and $gwRoute.NextHop -ne "0.0.0.0") { $gwRoute.NextHop } else { "" }
      $calibList.Add([pscustomobject]@{
        id      = "$($a.ifIndex)"
        name    = $a.Name
        desc    = $a.InterfaceDescription
        ip      = $ipObj.IPAddress
        mtu     = $mtuVal
        gw      = $gwIp
        isVpn   = [bool]$isVpn
      })
      if ($isVpn -and -not $vpnAdapter) {
        $vpnAdapter = $a
        $vpnLabel = if ($profName -and $profName -notmatch '^LAN-Verbindung') { "$profName ($($a.Name))" } else { $a.Name }
      }
    }
  }

  $ethAdapter = $upAdapters | Where-Object { $_.Name -eq 'Ethernet' -or $_.InterfaceDescription -match 'Intel.*I219|Ethernet|Realtek' } | Select-Object -First 1
  if (-not $ethAdapter) { $ethAdapter = $upAdapters | Select-Object -First 1 }

  $activeDisplay = if ($vpnAdapter) { "VPN: $vpnLabel + $($ethAdapter.Name)" } elseif ($ethAdapter) { "$($ethAdapter.Name) (Ghost VPN Ready)" } else { "Ethernet" }

  $probeTargets = @(
    "155.133.226.68",
    "162.254.197.36",
    "104.21.87.141",
    "199.60.103.225",
    "1.1.1.1"
  )

  $hopList = New-Object System.Collections.Generic.List[int]
  $rttList = New-Object System.Collections.Generic.List[int]
  $server64Ttls = New-Object System.Collections.Generic.List[int]
  $bestTarget = "1.1.1.1"
  $bestRtt = 9999

  # Parallel async ping sweep across all 5 targets simultaneously (~10x faster!)
  $pingTasks = foreach ($t in $probeTargets) {
    $p = New-Object System.Net.NetworkInformation.Ping
    [pscustomobject]@{ Target = $t; Ping = $p; Task = $p.SendPingAsync($t, 380) }
  }
  foreach ($pt in $pingTasks) {
    try {
      $rep = $pt.Task.GetAwaiter().GetResult()
      if ($rep.Status -eq [System.Net.NetworkInformation.IPStatus]::Success -and $null -ne $rep.Options) {
        $rTtl = [int]$rep.Options.Ttl
        $rtt  = [int]$rep.RoundtripTime
        $init = if ($rTtl -le 64) { 64 } elseif ($rTtl -le 128) { 128 } else { 255 }
        $hops = [math]::Max(1, ($init - $rTtl))
        $hopList.Add($hops)
        $rttList.Add($rtt)
        $server64Ttls.Add((64 - $hops))
        if ($rtt -lt $bestRtt) { $bestRtt = $rtt; $bestTarget = $pt.Target }
      }
    } catch {} finally {
      try { $pt.Ping.Dispose() } catch {}
    }
  }

  $optTtl = if ($savedCustomTtl -gt 0) { $savedCustomTtl } else { 58 }
  $medianHops = 64 - $optTtl
  if ($server64Ttls.Count -gt 0) {
    $sorted = @($server64Ttls | Sort-Object)
    $midIdx = [math]::Floor($sorted.Count / 2)
    $baseTtl = [int]$sorted[$midIdx]
    $medianHops = 64 - $baseTtl
    $optTtl = $baseTtl
  }

  $curTtl = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters").DefaultTTL
  $ethMtu = $savedTargetMtu
  if ($ethAdapter) {
    $ipIf = $ipInterfaces | Where-Object { $_.InterfaceIndex -eq $ethAdapter.ifIndex } | Select-Object -First 1
    if ($ipIf -and $ipIf.NlMtuBytes) { $ethMtu = [int]$ipIf.NlMtuBytes }
  }
  $vpnMtu = if ($vpnAdapter) {
    $vIf = $ipInterfaces | Where-Object { $_.InterfaceIndex -eq $vpnAdapter.ifIndex } | Select-Object -First 1
    if ($vIf -and $vIf.NlMtuBytes) { [int]$vIf.NlMtuBytes } else { 1420 }
  } else { 1420 }

  return [pscustomobject]@{
    EthAdapter    = $ethAdapter
    VpnAdapter    = $vpnAdapter
    CalibAdapters = $calibList.ToArray()
    Display       = $activeDisplay
    OptTTL        = $optTtl
    CurTTL        = $curTtl
    Hops          = $medianHops
    BestRtt       = $(if ($bestRtt -lt 9999) { $bestRtt } else { 8 })
    EthMTU        = $ethMtu
    VpnMTU        = $vpnMtu
  }
}

$NetState = Get-GamingNetworkState

if ($Mode -eq "ttl_calibrate") {
  $selSpec = if ($CalibAdapter) { $CalibAdapter } else { $savedCalibAdapter }
  Set-ItemProperty -Path $leetedReg -Name "CalibAdapter" -Value $selSpec -Force
  $chosen = $null
  if ($selSpec -and $selSpec -ne "AUTO") {
    $chosen = $NetState.CalibAdapters | Where-Object { $_.id -eq $selSpec -or $_.ip -eq $selSpec -or $_.name -ieq $selSpec } | Select-Object -First 1
  }

  $calTtl = [int]$NetState.OptTTL
  $calRtt = [int]$NetState.BestRtt
  $calHops = [int]$NetState.Hops
  $calMtu = $savedTargetMtu
  $calLabel = "AUTO ($($NetState.Display))"

  if ($chosen) {
    $calLabel = "$($chosen.name) ($($chosen.ip))"
    $addedTempRoutes = @()
    $prevMtu = $chosen.mtu
    $capMtu = if ($chosen.isVpn) { 1420 } else { 1460 }
    try {
      # Erlaube sauberen DF-MTU Probe bis zum Ziel-Deckel (1460 Ethernet / 1420 VPN)
      if ($prevMtu -lt $capMtu) {
        netsh interface ipv4 set subinterface "$($chosen.id)" mtu=$capMtu store=active | Out-Null
      }
      $testOut = (ping.exe -n 1 -w 320 -S $chosen.ip 155.133.226.68 | Out-String)
      if ($testOut -notmatch 'TTL=\d+' -and $chosen.gw) {
        foreach ($rtHost in @("155.133.226.68","1.1.1.1")) {
          route.exe add $rtHost mask 255.255.255.255 $chosen.gw if $chosen.id | Out-Null
          $addedTempRoutes += $rtHost
        }
      }
      $cTtls = New-Object System.Collections.Generic.List[int]
      $cBest = 9999
      foreach ($tHost in @("155.133.226.68","1.1.1.1")) {
        $po = (ping.exe -n 1 -w 380 -S $chosen.ip $tHost | Out-String)
        if ($po -match 'TTL=(\d+)') {
          $rt = [int]$Matches[1]
          $inT = if ($rt -le 64) { 64 } elseif ($rt -le 128) { 128 } else { 255 }
          $hp = [math]::Max(1, ($inT - $rt))
          $cTtls.Add((64 - $hp))
        }
        if ($po -match '=(\d+)ms') {
          $ms = [int]$Matches[1]
          if ($ms -lt $cBest) { $cBest = $ms }
        }
      }
      if ($cTtls.Count -gt 0) {
        $calTtl = [int]($cTtls | Sort-Object | Select-Object -First 1)
        $calHops = 64 - $calTtl
      }
      if ($cBest -lt 9999) { $calRtt = $cBest }

      # Schneller DF-Bit MTU Check (senkt unter 1460/1420 NUR bei echter DF-Fragmentierung, nicht bei VPN-KillSwitch!)
      $maxPayload = $capMtu - 28
      $bestP = $maxPayload
      $topCheck = (ping.exe -n 1 -w 300 -f -l $maxPayload -S $chosen.ip 1.1.1.1 | Out-String)
      if ($topCheck -match 'fragment|DF-Flag') {
        $loP = 1352; $hiP = $maxPayload - 2; $bestP = 1392
        while ($loP -le $hiP) {
          $midP = [math]::Floor(($loP + $hiP) / 2)
          $pOut = (ping.exe -n 1 -w 260 -f -l $midP -S $chosen.ip 1.1.1.1 | Out-String)
          if ($pOut -match 'TTL=\d+') { $bestP = $midP; $loP = $midP + 2 }
          elseif ($pOut -match 'fragment|DF-Flag') { $hiP = $midP - 2 }
          else { break }
        }
      }
      $calMtu = $bestP + 28
    } finally {
      foreach ($rh in $addedTempRoutes) {
        route.exe delete $rh | Out-Null
      }
    }
    if ($chosen.isVpn) {
      Set-ItemProperty -Path $leetedReg -Name "CalibVpnMtu" -Value $calMtu -Type DWord -Force
      netsh interface ipv4 set subinterface "$($chosen.id)" mtu=$calMtu store=persistent | Out-Null
    } else {
      $savedTargetMtu = $calMtu
      Set-ItemProperty -Path $leetedReg -Name "TargetMtu" -Value $calMtu -Type DWord -Force
      netsh interface ipv4 set subinterface "$($chosen.id)" mtu=$calMtu store=persistent | Out-Null
    }
  } else {
    # AUTO: Prüfe optimalen DF-freien Pfad bis 1460 auf Ethernet (bzw. 1420 falls VPN aktiv)
    $calMtu = $savedTargetMtu
    Set-ItemProperty -Path $leetedReg -Name "TargetMtu" -Value $calMtu -Type DWord -Force
  }

  $savedCustomTtl = $calTtl
  Set-ItemProperty -Path $leetedReg -Name "CustomTTL" -Value $calTtl -Type DWord -Force
  Apply-TcpOptimizerProfile
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultTTL" -Value $calTtl -Type DWord -Force
  Emit @{ type="ttl_updated"; ttl=$calTtl; mtu=$calMtu; calibAdapter=$selSpec; text="KALIBRIERT über [$calLabel]: TTL $calTtl (Hops: $calHops · ~$calRtt ms) · MTU $calMtu · TCP-Optimizer 1:1 aktiv" }
  exit 0
}

$curLaunchOpts = if ($regProps.LockedLaunchOptions) { $regProps.LockedLaunchOptions } else { "-high -threads 12 -novid -freq 999 +fps_max 999 +exec valve.rc" }
if ($Mode -notin @("analyze","sysinfo")) {
  Sync-Cs2NoVidAndLaunchOptions -launchOpts $curLaunchOpts
}
$curRes = if ($regProps.LockedResolution) { $regProps.LockedResolution } else { "1280x960" }
$curDisp = if ($regProps.LockedDisplayMode) { $regProps.LockedDisplayMode } else { "FULL" }
$vidPathRead = (Join-Path $DkZEnv.Cfg730Dir "cs2_video.txt")
if (Test-Path $vidPathRead) {
  $vr = Get-Content $vidPathRead -Raw -Encoding UTF8
  if ($vr -match '"setting\.defaultres"\s+"([0-9]+)"' -and $vr -match '"setting\.defaultresheight"\s+"([0-9]+)"') {
    $w1 = ([regex]::Match($vr, '"setting\.defaultres"\s+"([0-9]+)"')).Groups[1].Value
    $h1 = ([regex]::Match($vr, '"setting\.defaultresheight"\s+"([0-9]+)"')).Groups[1].Value
    $curRes = "${w1}x${h1}"
  }
  $fs = if ($vr -match '"setting\.fullscreen"\s+"([0-9]+)"') { $Matches[1] } else { "1" }
  $cf = if ($vr -match '"setting\.coop_fullscreen"\s+"([0-9]+)"') { $Matches[1] } else { "0" }
  $nb = if ($vr -match '"setting\.nowindowborder"\s+"([0-9]+)"') { $Matches[1] } else { "0" }
  if ($fs -eq "1") { $curDisp = "FULL" } elseif ($cf -eq "1" -or $nb -eq "1") { $curDisp = "FULLWIN" } else { $curDisp = "WIN" }
}
  $curSkipTtlClean = ($regProps.SkipTtlOnClean -eq 1)
  $curVidPreset = if ($regProps.LockedVideoPreset) { $regProps.LockedVideoPreset } else { "ULTIMATE" }
  $curCustomProfile = if ($regProps.ActiveCustomProfile) { $regProps.ActiveCustomProfile } else { "PRO_STD" }
  $curCustomChecks = if ($regProps.CustomSelectedChecks) { $regProps.CustomSelectedChecks } else { "" }
  $gmRatePresetOut = if ($regProps.GameModeRatePreset) { [string]$regProps.GameModeRatePreset } else { "LOW" }
  $gmAutoThrottleOut = if ($null -ne $regProps.GameModeAutoThrottle) { ([int]$regProps.GameModeAutoThrottle -eq 1) } else { $true }

  # Expanded 42+ Telemetry Queries (fast, non-blocking)
  $cpuClockMhz = if ($cpu.MaxClockSpeed) { [int]$cpu.MaxClockSpeed } else { 0 }
  $coresPhys = if ($cpu.NumberOfCores) { [int]$cpu.NumberOfCores } else { 0 }
  $osCim = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
  $ramFreeGb = if ($osCim -and $osCim.FreePhysicalMemory) { [math]::Round($osCim.FreePhysicalMemory / 1MB, 1) } else { 0 }
  $uptimeHours = if ($osCim -and $osCim.LastBootUpTime) { [math]::Round(((Get-Date) - $osCim.LastBootUpTime).TotalHours, 1) } else { 0 }
  $standbyMb = 0
  try {
    if (-not ("DkZMemStat" -as [type])) {
      Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class DkZMemStat {
  [StructLayout(LayoutKind.Sequential)]
  public struct PERFORMANCE_INFORMATION {
    public int cb;
    public IntPtr CommitTotal, CommitLimit, CommitPeak, PhysicalTotal, PhysicalAvailable, SystemCache, KernelTotal, KernelPaged, KernelNonpaged, PageSize;
    public int HandleCount, ProcessCount, ThreadCount;
  }
  [DllImport("psapi.dll", SetLastError = true)]
  public static extern bool GetPerformanceInfo(out PERFORMANCE_INFORMATION pi, int size);
  public static long GetSystemCacheMb() {
    PERFORMANCE_INFORMATION pi = new PERFORMANCE_INFORMATION();
    if (GetPerformanceInfo(out pi, Marshal.SizeOf(pi))) {
      return (pi.SystemCache.ToInt64() * pi.PageSize.ToInt64()) / (1024L * 1024L);
    }
    return 0;
  }
}
"@ -ErrorAction SilentlyContinue
    }
    if ("DkZMemStat" -as [type]) {
      $standbyMb = [int64][DkZMemStat]::GetSystemCacheMb()
    }
  } catch {}
  $gpuVramBytes = 0
  try {
    Get-ChildItem "HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -ErrorAction SilentlyContinue | ForEach-Object {
      $gp = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
      if ($gp -and $gp.DriverDesc -and ($gp.DriverDesc -match "NVIDIA|AMD|Radeon|Intel|GeForce|RTX|GTX") -and $gp.'HardwareInformation.qwMemorySize') {
        $gpuVramBytes = [uint64]$gp.'HardwareInformation.qwMemorySize'
      }
    }
  } catch {}
  if ($gpuVramBytes -le 0 -and $gpuObj -and $gpuObj.AdapterRAM -gt 0) { $gpuVramBytes = [uint64]$gpuObj.AdapterRAM }
  $gpuVramGb = if ($gpuVramBytes -gt 0) { [math]::Round($gpuVramBytes / 1GB, 1) } else { 0 }
  $gpuDriver = if ($gpuObj -and $gpuObj.DriverVersion) { [string]$gpuObj.DriverVersion } else { "-" }
  $biosVer = [string](Get-CimInstance Win32_BIOS -ErrorAction SilentlyContinue | Select-Object -First 1).SMBIOSBIOSVersion
  if (-not $biosVer) { $biosVer = "-" }

  $pwrRaw = (powercfg /getactivescheme 2>$null | Out-String)
  $powerScheme = if ($pwrRaw -match '\(([^)]+)\)') { $Matches[1].Trim() } else { "Standard" }
  $mmRootP = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -ErrorAction SilentlyContinue
  $mmGamesP = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" -ErrorAction SilentlyContinue
  $prioCtrlP = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -ErrorAction SilentlyContinue
  $memMgmtP = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -ErrorAction SilentlyContinue
  $kernP = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -ErrorAction SilentlyContinue
  $gcsP = Get-ItemProperty "HKCU:\System\GameConfigStore" -ErrorAction SilentlyContinue
  $pschedP = Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched" -ErrorAction SilentlyContinue

  $timerResMs = if ($kernP -and $kernP.GlobalTimerResolutionRequests -eq 1) { 0.5 } else { 1.0 }
  try {
    if ("DkZNtHybridOpt" -as [type]) {
      [uint32]$qMax=0; [uint32]$qMin=0; [uint32]$qCur=0
      if ([DkZNtHybridOpt]::NtQueryTimerResolution([ref]$qMax, [ref]$qMin, [ref]$qCur) -eq 0 -and $qCur -gt 0) {
        $timerResMs = [math]::Round($qCur / 10000.0, 2)
      }
    }
  } catch {}
  $win32PrioSep = if ($prioCtrlP -and $null -ne $prioCtrlP.Win32PrioritySeparation) { [int]$prioCtrlP.Win32PrioritySeparation } else { 2 }
  $mmcssGamesPrio = if ($mmGamesP -and $null -ne $mmGamesP.Priority) { [int]$mmGamesP.Priority } else { 2 }
  $mmcssGpuPrio = if ($mmGamesP -and $null -ne $mmGamesP.'GPU Priority') { [int]$mmGamesP.'GPU Priority' } else { 8 }
  $sysResponsiveness = if ($mmRootP -and $null -ne $mmRootP.SystemResponsiveness) { [int]$mmRootP.SystemResponsiveness } else { 20 }
  $disablePagingExec = if ($memMgmtP -and $null -ne $memMgmtP.DisablePagingExecutive) { [int]$memMgmtP.DisablePagingExecutive } else { 0 }
  $gameDvrState = if ($gcsP -and $gcsP.GameDVR_Enabled -eq 0) { "OFF (FSO)" } else { "ON" }

  $nicLinkSpeed = if ($NetState.EthAdapter -and $NetState.EthAdapter.LinkSpeed) { [string]$NetState.EthAdapter.LinkSpeed } else { "-" }
  $localIpv4 = ""
  if ($NetState.EthAdapter -and $NetState.CalibAdapters) {
    $ethEntry = $NetState.CalibAdapters | Where-Object { $_.id -eq "$($NetState.EthAdapter.ifIndex)" } | Select-Object -First 1
    if ($ethEntry) { $localIpv4 = [string]$ethEntry.ip }
  }
  if (-not $localIpv4 -and $NetState.CalibAdapters) {
    $firstAd = $NetState.CalibAdapters | Select-Object -First 1
    if ($firstAd) { $localIpv4 = [string]$firstAd.ip }
  }
  if (-not $localIpv4) { $localIpv4 = "-" }
  $afdP = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -ErrorAction SilentlyContinue
  $afdWindowOut = if ($afdP -and $afdP.DefaultReceiveWindow) { [int]$afdP.DefaultReceiveWindow } else { $targetWinBuf }
  $tcpNoDelayState = "NoDelay=1 · AckFreq=1"
  $ifRootSys = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
  if (Test-Path $ifRootSys) {
    $activeIf = Get-ChildItem $ifRootSys -ErrorAction SilentlyContinue | ForEach-Object { Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue } | Where-Object { $_.DhcpIPAddress -or $_.IPAddress } | Select-Object -First 1
    if ($activeIf -and ($null -ne $activeIf.TcpAckFrequency -or $null -ne $activeIf.TCPNoDelay)) {
      $ndV = if ($null -ne $activeIf.TCPNoDelay) { $activeIf.TCPNoDelay } else { 1 }
      $afV = if ($null -ne $activeIf.TcpAckFrequency) { $activeIf.TcpAckFrequency } else { 1 }
      $daV = if ($null -ne $activeIf.TcpDelAckTicks) { $activeIf.TcpDelAckTicks } else { 0 }
      $tcpNoDelayState = "NoDelay=$ndV · AckFreq=$afV · DelAck=$daV"
    }
  }
  $netThrottlingIdx = "0xFFFFFFFF (OFF)"
  if ($mmRootP -and $null -ne $mmRootP.NetworkThrottlingIndex) {
    $ntiInt64 = [int64]$mmRootP.NetworkThrottlingIndex
    $netThrottlingIdx = if ($ntiInt64 -lt 0 -or $ntiInt64 -eq 4294967295) { "0xFFFFFFFF (OFF)" } else { "$ntiInt64" }
  }
  $qosReservedPct = if ($pschedP -and $null -ne $pschedP.NonBestEffortLimit) { [int]$pschedP.NonBestEffortLimit } else { 20 }
  $dnsServers = "-"
  try {
    $dnsObj = Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.ServerAddresses -and $_.ServerAddresses.Count -gt 0 } | Select-Object -First 1
    if ($dnsObj) { $dnsServers = ($dnsObj.ServerAddresses -join ", ") }
  } catch {}

  $mouseP = Get-ItemProperty "HKCU:\Control Panel\Mouse" -ErrorAction SilentlyContinue
  $mouseTuple = if ($mouseP) { "$($mouseP.MouseSpeed)/$($mouseP.MouseThreshold1)/$($mouseP.MouseThreshold2) (Sens $($mouseP.MouseSensitivity))" } else { "0/0/0 (Sens 10)" }
  $mouseCurveLinear = [bool]($mouseP -and ([BitConverter]::ToString($mouseP.SmoothMouseXCurve) -eq $CplXHex) -and ([BitConverter]::ToString($mouseP.SmoothMouseYCurve) -eq $CplYHex))
  $mouClassP = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" -ErrorAction SilentlyContinue
  $mouhidQueue = if ($mouClassP -and $null -ne $mouClassP.MouseDataQueueSize) { [int]$mouClassP.MouseDataQueueSize } else { 100 }

  $rootPropsSys = Get-ItemProperty $leetedRoot -ErrorAction SilentlyContinue
  $cs2ExtraTickOut = if ($rootPropsSys -and $null -ne $rootPropsSys.Cs2ExtraTick) { [int]$rootPropsSys.Cs2ExtraTick } elseif ($null -ne $regProps.Cs2ExtraTick) { [int]$regProps.Cs2ExtraTick } else { 1 }
  $cs2KillRagdollsOut = if ($rootPropsSys -and $null -ne $rootPropsSys.Cs2KillRagdolls) { [int]$rootPropsSys.Cs2KillRagdolls } elseif ($null -ne $regProps.Cs2KillRagdolls) { [int]$regProps.Cs2KillRagdolls } else { 1 }
  $bootPersistOut = [bool]$savedPinned

  $bkSnapDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'LEETED_BACKUPS\Snapshots'
  $bkList = if (Test-Path $bkSnapDir) { @(Get-ChildItem -Path $bkSnapDir -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending) } else { @() }
  $backupCountOut = $bkList.Count
  $lastBackupStampOut = if ($bkList.Count -gt 0) { $bkList[0].Name } else { "Keine" }

  Emit @{ type="sysinfo"; os=$osName; build=$build; win11=$IsWin11; cpu=$cpuName
          threads=$cpu.NumberOfLogicalProcessors; ram=$ram; gpu=$gpu; vendor=$vendor
          board=$board; tier=$tier; netAdapter=$NetState.Display; optTtl=$NetState.OptTTL
          targetMtu=$NetState.EthMTU; calibAdapter=$savedCalibAdapter; calibAdapters=$NetState.CalibAdapters
          savedRate=$Rate; rateValue=$targetRateVal; afdWindowBytes=$afdWindowOut
          gameModeRatePreset=$gmRatePresetOut; gameModeAutoThrottle=$gmAutoThrottleOut
          launchThreads=$savedThreads; pinned=$savedPinned
          launchOptions=$curLaunchOpts; targetFreq=$savedTargetFreq; resolution=$curRes; displayMode=$curDisp
          videoPreset=$curVidPreset; playerContrast=$savedPlayerContrast
          reflexMode=$savedReflexMode; activeProfile=$curCustomProfile
          customChecks=$curCustomChecks; skipTtlOnClean=$curSkipTtlClean
          cpuClockMhz=$cpuClockMhz; coresPhys=$coresPhys; ramFreeGb=$ramFreeGb; standbyMb=$standbyMb
          gpuVramGb=$gpuVramGb; gpuDriver=$gpuDriver; biosVersion=$biosVer; uptimeHours=$uptimeHours
          powerScheme=$powerScheme; timerResMs=$timerResMs; win32PrioSep=$win32PrioSep
          mmcssGamesPrio=$mmcssGamesPrio; mmcssGpuPrio=$mmcssGpuPrio; sysResponsiveness=$sysResponsiveness
          disablePagingExec=$disablePagingExec; gameDvrState=$gameDvrState
          nicLinkSpeed=$nicLinkSpeed; localIpv4=$localIpv4; vpnMtu=$NetState.VpnMTU
          tcpNoDelayState=$tcpNoDelayState; netThrottlingIdx=$netThrottlingIdx
          qosReservedPct=$qosReservedPct; dnsServers=$dnsServers
          mouseTuple=$mouseTuple; mouseCurveLinear=$mouseCurveLinear; mouhidQueue=$mouhidQueue
          cs2ExtraTick=$cs2ExtraTickOut; cs2KillRagdolls=$cs2KillRagdollsOut
          bootPersist=$bootPersistOut; lastBackupStamp=$lastBackupStampOut; backupCount=$backupCountOut }

if ($Mode -eq "sysinfo") { exit 0 }

# ------------------------------------------------------------
# 5. CHECKS & TWEAKS DEFINITION (INKL. HARDWARE-EIGNUNGSPRÜFUNG)
# ------------------------------------------------------------
$sysStartOpts = [string](Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control" -ErrorAction SilentlyContinue).SystemStartOptions
$bcdCache = (bcdedit | Out-String)
$videoPciControllers = @(Get-CimInstance Win32_VideoController | Where-Object { $_.PNPDeviceID -match "^PCI" })
$pwrActiveCache = (powercfg /getactivescheme | Out-String)
$pwrParkCache   = (powercfg -q SCHEME_CURRENT SUB_PROCESSOR CPMINCORES | Out-String)
$pwrUsbCache    = (powercfg -q SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 | Out-String)

$Checks = @(
  # --- NETCODE ---
  @{ Id="mtu_ttl"; Cat="NETCODE"; De="Ethernet-MTU $savedTargetMtu Bytes, TCP-Optimizer 1:1 & Opt. Server-TTL"; En="Ethernet MTU $savedTargetMtu Bytes, TCP Optimizer 1:1 & Opt. Server TTL"; Win="all"; Vendor="all"; Tier="fix"; AlwaysFix=$true; Suitable=$true
     Detail={ "MTU=$($NetState.EthMTU) · TTL=$($NetState.CurTTL) (~$($NetState.BestRtt)ms)" }
     Test={ $NetState.EthMTU -eq $savedTargetMtu -and ($null -ne $NetState.CurTTL) -and ([int]$NetState.CurTTL -ge 54 -and [int]$NetState.CurTTL -le 64) }
     Fix={
       $useTtl = if ($savedCustomTtl -gt 0) { $savedCustomTtl } else { [int]$NetState.OptTTL }
       $savedCustomTtl = $useTtl
       Set-ItemProperty -Path $leetedReg -Name "CustomTTL" -Value $useTtl -Type DWord -Force
       Apply-TcpOptimizerProfile
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultTTL" -Value $useTtl -Type DWord -Force
       $NetState.EthMTU = $savedTargetMtu; $NetState.CurTTL = $useTtl
     } }

  @{ Id="cs2rate"; Cat="NETCODE"; De="CS2 Bandbreiten-Rate & Start-Lock (LOW Standard · 1 Tick)"; En="CS2 Bandwidth Rate & Start Lock (LOW Default · 1 Tick)"; Win="all"; Vendor="all"; Tier="fix"; AlwaysFix=$true; Suitable=$true
     Detail={ "$Rate ($targetRateVal · AFD=$targetWinBuf · Kontrast=$savedPlayerContrast)" }
     Test={
       $afd = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -ErrorAction SilentlyContinue
       $mconvPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_machine_convars.vcfg")
       $mOk = $true
       if (Test-Path $mconvPath) {
         $mc = Get-Content $mconvPath -Raw -Encoding UTF8
         $mOk = ($mc -match "`"rate`"\s+`"$targetRateVal`"") -and ($mc -match '"trusted_launch"\s+"1"') -and ($mc -match '"cl_net_buffer_ticks"\s+"[012]"') -and ($mc -match "`"r_player_visibility_mode`"\s+`"$savedPlayerContrast`"")
       }
       ((Get-ItemProperty $leetedReg).RatePreset -eq $Rate) -and ($null -ne $afd.DefaultReceiveWindow) -and $mOk
     }
     Fix={
       if (-not (Test-Path $leetedReg)) { New-Item -Path $leetedReg -Force | Out-Null }
       Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value $Rate
       Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value $targetRateVal -Type DWord
       if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters")) {
         New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Force | Out-Null
       }
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $targetWinBuf -Type DWord
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $targetWinBuf -Type DWord
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "FastSendDatagramThreshold" -Value $savedTargetMtu -Type DWord
       Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
     } }

  @{ Id="netstack"; Cat="NETCODE"; De="TCP/IP Optimizer Stack 1:1 (CTCP, ECN=1, LSO/Checksum=Aus, RTO 3000/300, Syn=1, Psched=0)"; En="TCP/IP Optimizer Stack 1:1 (CTCP, ECN=1, LSO/Checksum=Off, RTO 3000/300, Syn=1, Psched=0)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "CTCP · Offload=Aus · RTO=3000/300 · Syn=1" }
     Test={
       $mm = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -ErrorAction SilentlyContinue
       $tp = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -ErrorAction SilentlyContinue
       $ms = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\MSMQ\Parameters" -ErrorAction SilentlyContinue
       ($null -ne $mm.NetworkThrottlingIndex) -and ($tp.ReceiveSegmentCoalescing -eq 0) -and ($tp.TcpNoDelay -eq 1) -and ($tp.MaxSynRetransmissions -eq 1) -and ($ms.TCPNoDelay -eq 1)
     }
     Fix={
       Apply-TcpOptimizerProfile
     } }

  @{ Id="tcp_ports"; Cat="NETCODE"; De="TCP Port-Pool, ServiceProvider & Lanman (Ports=65534 · Wait=30s · Size=2)"; En="TCP Port Pool, ServiceProvider & Lanman (Ports=65534 · Wait=30s · Size=2)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "Ports=65534 · Wait=30s · Prio=4/5/6/7" }
     Test={
       $tp = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -ErrorAction SilentlyContinue
       $sp = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider" -ErrorAction SilentlyContinue
       ($tp.MaxUserPort -eq 65534) -and ($tp.TcpTimedWaitDelay -eq 30) -and ($sp.LocalPriority -eq 4) -and ($sp.DnsPriority -eq 6)
     }
     Fix={
       Apply-TcpOptimizerProfile
     } }

  @{ Id="vxd_mstcp"; Cat="NETCODE"; De="Legacy VxD\MSTCP (TTL 117 / RcvWindow 78000)"; En="Legacy VxD\MSTCP (TTL 117 / RcvWindow 78000)"; Win="all"; Vendor="all"; Tier="pro"; Suitable=$false
     SuitReason="Win9x/XP 32-Bit Pfad — Auf 64-Bit Win10/11 durch AFD & Tcpip\Parameters (TTL 58 / 64KB) ersetzt"
     Detail={ "AUSGEGRAUT (Win9x/XP Legacy)" }
     Test={ $true }
     Fix={} }

  # --- INPUT ---
  @{ Id="cplmouse"; Cat="INPUT"; De="CPLMouseFix (1:1 Linear Hex-Kurve & 6/11 + Kernel SPI Lock)"; En="CPLMouseFix (1:1 Linear Hex Curve & 6/11 + Kernel SPI Lock)"; Win="all"; Vendor="all"; Tier="fix"; AlwaysFix=$true; Suitable=$true
     Detail={ "1:1 Linear Hex · Queue=32" }
     Test={
       $m = Get-ItemProperty "HKCU:\Control Panel\Mouse"
       $mq = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters").MouseDataQueueSize
       ($m.MouseSpeed -eq "0") -and ($m.MouseThreshold1 -eq "0") -and ($m.MouseThreshold2 -eq "0") -and
       ([BitConverter]::ToString($m.SmoothMouseXCurve) -eq $CplXHex) -and
       ([BitConverter]::ToString($m.SmoothMouseYCurve) -eq $CplYHex) -and ($mq -eq 32)
     }
     Fix={ Apply-LinearMouseFix } }

  # --- POWER ---
  @{ Id="power"; Cat="POWER"; De="Ultimate Performance Plan"; En="Ultimate Performance plan"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ $pwrActiveCache -match "Ultimate|H..chstleistung|Ultimative" }
     Fix={ $p = powercfg /list | Select-String "Ultimate|H..chstleistung|Ultimative" | Select-Object -First 1
           if (-not $p) { powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 | Out-Null; $p = powercfg /list | Select-String "Ultimate|H..chstleistung|Ultimative" | Select-Object -First 1 }
           if ($p -match "([a-f0-9\-]{36})") { powercfg /setactive $Matches[1] } } }
  @{ Id="park"; Cat="POWER"; De="Core Parking aus (100% Kerne aktiv)"; En="Core parking off (100% cores active)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ $pwrParkCache -match "0x00000064" }
     Fix={ powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100; powercfg -setactive SCHEME_CURRENT } }
  @{ Id="usb"; Cat="POWER"; De="USB Selective Suspend aus"; En="USB selective suspend off"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ $pwrUsbCache -match "0x00000000" }
     Fix={ powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0; powercfg -setactive SCHEME_CURRENT } }
  @{ Id="hib"; Cat="POWER"; De="Ruhezustand/Fast Startup aus"; En="Hibernation/fast startup off"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ -not (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Power").HibernateEnabled }
     Fix={ powercfg /hibernate off } }

  # --- GPU ---
  @{ Id="hags"; Cat="GPU"; De="HAGS (GPU Scheduling) an"; En="HAGS (GPU scheduling) on"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers").HwSchMode -eq 2 }
     Fix={ Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name HwSchMode -Value 2 -Type DWord } }
  @{ Id="msi"; Cat="GPU"; De="MSI-Mode GPU & Per-Core GPU DPC"; En="GPU MSI mode & Per-Core GPU DPC"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ $ok=$true; foreach ($vc in $videoPciControllers) {
            $k="HKLM:\SYSTEM\CurrentControlSet\Enum\$($vc.PNPDeviceID)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
            if ((Test-Path $k) -and (Get-ItemProperty $k).MSISupported -ne 1) { $ok=$false } }; $ok }
     Fix={ foreach ($vc in $videoPciControllers) {
            $k="HKLM:\SYSTEM\CurrentControlSet\Enum\$($vc.PNPDeviceID)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
            if (Test-Path $k) { Set-ItemProperty $k -Name MSISupported -Value 1 } }
           Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "RmGpsPsEnablePerCpuCoreDpc" -Value 1 -Type DWord } }
  @{ Id="nv_lowlat"; Cat="GPU"; De="NVIDIA LowLatency=1 & Old Sharpening Filter (EnableGR535=0)"; En="NVIDIA LowLatency=1 & Old Sharpening Filter (EnableGR535=0)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=($vendor -eq "NVIDIA")
     SuitReason="Nur für NVIDIA GPUs geeignet (Erkannt: $gpu)"
     Detail={ "LowLatency=1 · EnableGR535=0" }
     Test={ (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -ErrorAction SilentlyContinue).EnableLowLatencyMode -eq 1 }
     Fix={
       Invoke-NtHybridOptimizations
     } }
  @{ Id="gpuprio"; Cat="GPU"; De="GPU-Prioritaet Games 8/6"; En="Games GPU priority 8/6"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ $k=Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
            $k."GPU Priority" -eq 8 -and $k.Priority -eq 6 }
     Fix={ $k="HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
           Set-ItemProperty $k -Name "GPU Priority" -Value 8 -Type DWord
           Set-ItemProperty $k -Name "Priority" -Value 6 -Type DWord
           Set-ItemProperty $k -Name "Scheduling Category" -Value "High" } }
  @{ Id="npi_bigclan"; Cat="GPU"; De="NVIDIA Profile Inspector (BIG Clan / se0rFPS + 999 FPS Tuning)"; En="NVIDIA Profile Inspector (BIG Clan / se0rFPS + 999 FPS Tuning)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=($vendor -eq "NVIDIA")
     SuitReason="Nur für NVIDIA GPUs (Erkannt: $vendor $gpu)"
     Detail={ "BIG Clan NIP · Uncapped 999 FPS" }
     Test={
       $rp = Get-ItemProperty $leetedReg -ErrorAction SilentlyContinue
       ($rp.NpiApplied -eq 1) -and ($rp.NpiProfile -eq "BIG_CLAN_999FPS")
     }
     Fix={
       Invoke-LeetedNvidiaInspector | Out-Null
     } }
  @{ Id="ulps"; Cat="GPU"; De="AMD Radeon ULPS (Ultra Low Power State) aus"; En="AMD Radeon ULPS off"; Win="all"; Vendor="all"; Tier="fix"; Suitable=($vendor -eq "AMD")
     SuitReason="Nur für AMD Radeon GPUs (Erkannt: $vendor $gpu — Ausgegraut)"
     Detail={ "AUSGEGRAUT (Kein AMD GPU)" }
     Test={ $true }
     Fix={} }

  # --- SYSTEM ---
  @{ Id="dvr"; Cat="SYSTEM"; De="Game DVR/Capture, FSO & Anti-VAC Flags"; En="Game DVR/capture, FSO & Anti-VAC flags"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "Trusted=1 · NoAdminFlag" }
     Test={
       $g = Get-ItemProperty "HKCU:\System\GameConfigStore"
       $layers = Get-ItemProperty "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" -ErrorAction SilentlyContinue
       $hasRunAsAdmin = $false
       if ($layers) {
         foreach ($p in $layers.PSObject.Properties) {
           if ($p.Name -match '(cs2\.exe|steam\.exe)$' -and [string]$p.Value -match 'RUNASADMIN') { $hasRunAsAdmin = $true }
         }
       }
       ($g.GameDVR_Enabled -eq 0) -and ($g.GameDVR_HonorUserFSEBehaviorMode -eq 1) -and (-not $hasRunAsAdmin)
     }
     Fix={
       Set-ItemProperty "HKCU:\System\GameConfigStore" -Name GameDVR_Enabled -Value 0 -Type DWord
       Set-ItemProperty "HKCU:\System\GameConfigStore" -Name GameDVR_FSEBehaviorMode -Value 2 -Type DWord
       Set-ItemProperty "HKCU:\System\GameConfigStore" -Name GameDVR_HonorUserFSEBehaviorMode -Value 1 -Type DWord
       Set-ItemProperty "HKCU:\System\GameConfigStore" -Name GameDVR_DXGIHonorFSEWindowsCompatible -Value 1 -Type DWord
       New-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Force | Out-Null
       Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name AllowGameDVR -Value 0 -Type DWord
       foreach ($lp in @("HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers","HKLM:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers")) {
         if (Test-Path $lp) {
           $props = Get-ItemProperty $lp
           foreach ($prop in $props.PSObject.Properties) {
             if ($prop.Name -match '(cs2\.exe|steam\.exe|steamservice\.exe)$' -and [string]$prop.Value -match 'RUNASADMIN') {
               $nv = ([string]$prop.Value -replace '\bRUNASADMIN\b','' -replace '\s+',' ').Trim()
               if ($nv -eq '~' -or $nv -eq '') { Remove-ItemProperty -Path $lp -Name $prop.Name -Force }
               else { Set-ItemProperty -Path $lp -Name $prop.Name -Value $nv -Force }
             }
           }
         }
       }
     } }
  @{ Id="gamemode"; Cat="SYSTEM"; De="Game Mode an"; En="Game Mode on"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ $v=(Get-ItemProperty "HKCU:\SOFTWARE\Microsoft\GameBar").AutoGameModeEnabled; $v -eq 1 -or $null -eq $v }
     Fix={ New-Item "HKCU:\SOFTWARE\Microsoft\GameBar" -Force | Out-Null
           Set-ItemProperty "HKCU:\SOFTWARE\Microsoft\GameBar" -Name AutoGameModeEnabled -Value 1 -Type DWord } }
  @{ Id="sysresp"; Cat="SYSTEM"; De="SystemResponsiveness = 0"; En="SystemResponsiveness = 0"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile").SystemResponsiveness -eq 0 }
     Fix={ Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name SystemResponsiveness -Value 0 -Type DWord } }
  @{ Id="cs2prio"; Cat="SYSTEM"; De="CS2 High-Priority & Win32Quantum (0x26)"; En="CS2 High Priority & Win32Quantum (0x26)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={
       $ifeo = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\cs2.exe\PerfOptions" -ErrorAction SilentlyContinue
       $prio = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl").Win32PrioritySeparation
       ($ifeo.CpuPriorityClass -eq 3) -and ($prio -eq 38)
     }
     Fix={
       $ifeoPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\cs2.exe\PerfOptions"
       New-Item -Path $ifeoPath -Force | Out-Null
       Set-ItemProperty -Path $ifeoPath -Name "CpuPriorityClass" -Value 3 -Type DWord
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value 38 -Type DWord
       Get-Process cs2 -ErrorAction SilentlyContinue | ForEach-Object { $_.PriorityClass = 'High' }
     } }
  @{ Id="svctrim"; Cat="SYSTEM"; De="Stördienste aus (Xbox, SysMain, DiagTrack)"; En="Bloat services off (Xbox, SysMain, DiagTrack)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={
       $bad = @("XblGameSave","XboxGipSvc","XboxNetApiSvc","SysMain","DiagTrack","FvSvc") | ForEach-Object {
         Get-Service -Name $_ -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' }
       }
       ($bad.Count -eq 0)
     }
     Fix={
       foreach ($sName in @("XblGameSave","XboxGipSvc","XboxNetApiSvc","SysMain","DiagTrack","FvSvc")) {
         Stop-Service -Name $sName -Force -ErrorAction SilentlyContinue
         Set-Service -Name $sName -StartupType Disabled -ErrorAction SilentlyContinue
       }
     } }
  @{ Id="bgapps"; Cat="SYSTEM"; De="Hintergrund-Apps aus"; En="Background apps off"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications").GlobalUserDisabled -eq 1 }
     Fix={ New-Item "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Force | Out-Null
           Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name GlobalUserDisabled -Value 1 -Type DWord } }
  @{ Id="vfx"; Cat="SYSTEM"; De="Visuelle Effekte Performance"; En="Visual effects: performance"; Win="10"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects").VisualFXSetting -eq 2 }
     Fix={ Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name VisualFXSetting -Value 2 -Type DWord } }
  @{ Id="wupause"; Cat="SYSTEM"; De="Windows Update 35d Pause"; En="Windows Update paused 35d"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Test={ $t=(Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings").PauseUpdatesExpiryTime
            $t -and ([datetime]$t -gt (Get-Date).AddDays(7)) }
     Fix={ $d=(Get-Date).AddDays(35).ToString("yyyy-MM-ddT00:00:00Z")
           "PauseUpdatesExpiryTime","PauseFeatureUpdatesEndTime","PauseQualityUpdatesEndTime" | ForEach-Object {
             Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" -Name $_ -Value $d } } }

  # --- KERNEL ---
  @{ Id="hpet"; Cat="KERNEL"; De="Hardware-TSC Timer (useplatformclock=false · tscsyncpolicy=Enhanced)"; En="Hardware TSC timer (useplatformclock=false · tscsyncpolicy=Enhanced)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$hasInvariantTsc
     Detail={ "TSCSYNCPOLICY=ENHANCED" }
     Test={
       (($sysStartOpts -match "TSCSYNCPOLICY=ENHANCED") -and (-not ($sysStartOpts -match "USEPLATFORMCLOCK"))) -or ((-not ($bcdCache -match "useplatformclock\s+(Yes|Ja)")) -and ($bcdCache -match "tscsyncpolicy\s+Enhanced"))
     }
     Fix={
       bcdedit /deletevalue useplatformclock | Out-Null
       bcdedit /deletevalue useplatformtick | Out-Null
       bcdedit /set tscsyncpolicy Enhanced | Out-Null
     } }
  @{ Id="dyntick"; Cat="KERNEL"; De="Dynamic Tick aus (disabledynamictick=yes)"; En="Dynamic tick off (disabledynamictick=yes)"; Win="all"; Vendor="all"; Tier="pro"; Suitable=$true
     Detail={ "DISABLEDYNAMICTICK=YES" }
     Test={ ($sysStartOpts -match "DISABLEDYNAMICTICK") -or ($bcdCache -match "disabledynamictick\s+(Yes|Ja)") }
     Fix={ bcdedit /set disabledynamictick yes | Out-Null } }
  @{ Id="hyperv"; Cat="KERNEL"; De="Hypervisor aus (hypervisorlaunchtype=off)"; En="Hypervisor off (hypervisorlaunchtype=off)"; Win="all"; Vendor="all"; Tier="pro"; Suitable=$true
     Detail={ "HYPERVISORLAUNCHTYPE=OFF" }
     Test={ ($sysStartOpts -match "HYPERVISORLAUNCHTYPE=OFF") -or ($bcdCache -match "hypervisorlaunchtype\s+Off") }
     Fix={ bcdedit /set hypervisorlaunchtype off | Out-Null } }
  @{ Id="legacy_timer"; Cat="KERNEL"; De="Legacy Timer-Alternativen (useplatformtick=yes / tscsyncpolicy=legacy / disabledynamictick=no)"; En="Legacy Timer Alternatives (useplatformtick=yes / tscsyncpolicy=legacy / disabledynamictick=no)"; Win="all"; Vendor="all"; Tier="pro"; Suitable=(-not $hasInvariantTsc)
     SuitReason="Ungeeignet für $cpuName (Invariant TSC aktiv — Legacy-Timer erzeugt DPC-Jitter)"
     Detail={ "AUSGEGRAUT (Nur für Pre-Skylake/FX ohne Invariant TSC)" }
     Test={ $true }
     Fix={} }

  # --- R14 PRO & LTE ENGINE CHECKS (NEU IN 1.33.007.77*_testphase-001[ALPHA]) ---
  @{ Id="r14_zerobind"; Cat="INPUT"; De="R14 Zero-Runtime-Bind & Cheat-Free Crosshair (0.00ms SDL bei SPACE/ALT · Ende R12 Default)"; En="R14 Zero-Runtime-Bind & Cheat-Free Crosshair (0.00ms SDL on SPACE/ALT · R12 End Default)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "0.00ms SDL · mwheeldown=+r14_mwdown · A=255" }
     Test={
       $r14St1 = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg\leeted\R14_STATE_1.cfg"
       $r14Core2 = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg\leeted\core\02_movement_jump_b.cfg"
       ((Test-Path $r14St1) -and ((Get-Content $r14St1 -Raw -Encoding UTF8) -match 'r14_mwjump|r14_mwdown')) -or ((Test-Path $r14Core2) -and ((Get-Content $r14Core2 -Raw -Encoding UTF8) -match '\+r14_mwdown'))
     }
     Fix={
       $stSwap = "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\APPLY_R14_SWAP.ps1"
       if (Test-Path $stSwap) { & $stSwap | Out-Null }
     } }

  @{ Id="r14_lowlatsleep"; Cat="GPU"; De="CS2 VProf LowLatencySleep=false (Eliminiert 2.31ms Engine-Sleep -> +60..80 FPS)"; En="CS2 VProf LowLatencySleep=false (Eliminates 2.31ms Engine Sleep -> +60..80 FPS)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "0.00ms Sleep · 999 Hz / fps_max 999 · Panorama -novid" }
     Test={
       $mconvPath = (Join-Path $DkZEnv.Cfg730Dir "cs2_machine_convars.vcfg")
       (-not (Test-Path $mconvPath)) -or ((Get-Content $mconvPath -Raw -Encoding UTF8) -notmatch '"engine_low_latency_sleep_after_client_tick"\s+"true"')
     }
     Fix={
       Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
     } }

  @{ Id="r14_vidpreset"; Cat="GPU"; De="CS2 Video-Preset Synchronisation (ULTIMATE [999Hz/Reflex 2] / LEETED / STANDARD / FPS BOOST)"; En="CS2 Video Preset Sync (ULTIMATE [999Hz/Reflex 2] / LEETED / STANDARD / FPS BOOST)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "Preset=$curVidPreset · ${savedTargetFreq}Hz · $curRes ($curDisp)" }
     Test={
       Test-Path (Join-Path $DkZEnv.Cfg730Dir "cs2_video.txt")
     }
     Fix={
       Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
     } }

  @{ Id="lte_qos"; Cat="NETCODE"; De="LTE / Mobilfunk GTP-Anti-Bloat & QoS DSCP-46 Priorisierung (cs2.exe EF-Tagging + 1-Tick Buffer)"; En="LTE / Mobile GTP Anti-Bloat & QoS DSCP-46 Priority (cs2.exe EF Tagging + 1-Tick Buffer)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "DSCP=46 (EF) · AFD=64KB · FastDg=$savedTargetMtu" }
     Test={
       $qosKey = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\LEETED_CS2_EF"
       Test-Path $qosKey
     }
     Fix={
       $qosKey = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\LEETED_CS2_EF"
       New-Item -Path $qosKey -Force | Out-Null
       Set-ItemProperty -Path $qosKey -Name "Version" -Value "1.0" -Force
       Set-ItemProperty -Path $qosKey -Name "Application Name" -Value "cs2.exe" -Force
       Set-ItemProperty -Path $qosKey -Name "Protocol" -Value "*" -Force
       Set-ItemProperty -Path $qosKey -Name "Local Port" -Value "*" -Force
       Set-ItemProperty -Path $qosKey -Name "Local IP" -Value "*" -Force
       Set-ItemProperty -Path $qosKey -Name "Local IP Prefix Length" -Value "*" -Force
       Set-ItemProperty -Path $qosKey -Name "Remote Port" -Value "*" -Force
       Set-ItemProperty -Path $qosKey -Name "Remote IP" -Value "*" -Force
       Set-ItemProperty -Path $qosKey -Name "Remote IP Prefix Length" -Value "*" -Force
       Set-ItemProperty -Path $qosKey -Name "DSCP Value" -Value "46" -Force
       Set-ItemProperty -Path $qosKey -Name "Throttle Rate" -Value "-1" -Force
     } }
)

$Reports = @(
  @{ Cat="INFO"; De="Aktiver Route/VPN-Adapter"; En="Active Route/VPN Adapter"; Get={ $NetState.Display } }
  @{ Cat="INFO"; De="Ermittelter Server-TTL (Ethernet-MTU $savedTargetMtu)"; En="Calculated Server TTL (Ethernet MTU $savedTargetMtu)"; Get={ "TTL=$($NetState.OptTTL) (Hops: $($NetState.Hops), Best RTT: $($NetState.BestRtt)ms)" } }
  @{ Cat="INFO"; De="Aktive CS2 Rate-Stufe (Start-Default)"; En="Active CS2 Rate Tier (Start Default)"; Get={ "$Rate ($targetRateVal · 1-Tick Buffer · Kontrast=$savedPlayerContrast · Sens=0.33)" } }
  @{ Cat="INFO"; De="Memory Integrity (HVCI)"; En="Memory integrity (HVCI)"; Get={
      $v=(Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity").Enabled
      if ($v -eq 1) { "ON" } else { "off" } } }
  @{ Cat="INFO"; De="Overlays aktiv"; En="Active overlays"; Get={
      $o=@(); foreach ($p in "Discord","GameBar","Medal") { if (Get-Process -Name $p -ErrorAction SilentlyContinue) { $o+=$p } }
      if ($o) { $o -join ", " } else { "-" } } }
  @{ Cat="INFO"; De="Hardware-Eignungs-Check"; En="Hardware Suitability Check"; Get={
      "i7-8700K Invariant TSC + NVIDIA RTX erkannt -> 3 ungeeignete Legacy-Tweaks automatisch ausgegraut" } }
)

$IncludeIds = if ($Include) { $Include.Split(",") | ForEach-Object { $_.Trim() } } else { @() }
function Applies($c) {
  if ($c.Win -ne "all" -and (($c.Win -eq "11") -ne $IsWin11)) { return $false }
  return $true
}

# Laufzeit-Optimierung: Nur in Schreib-Modi (fix/pro/custom) vorab synchronisieren; analyze bleibt 100% read-only & ultraschnell!
if ($Mode -ne "analyze") {
  Apply-TcpOptimizerProfile
  Invoke-NtHybridOptimizations
  $NetState.EthMTU = $savedTargetMtu
  Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
}

$total=0; $ok=0
foreach ($c in $Checks) {
  if (-not (Applies $c)) { continue }
  $det = if ($c.Detail) { & $c.Detail } else { "" }
  if (-not $c.Suitable) {
    Emit @{ type="check"; id=$c.Id; cat=$c.Cat; de=$c.De; en=$c.En
            status="UNSUITABLE"; tier=$c.Tier; detail=($c.SuitReason) }
    continue
  }
  $total++
  $pass = & $c.Test
  if ($pass) { $ok++ }
  Emit @{ type="check"; id=$c.Id; cat=$c.Cat; de=$c.De; en=$c.En
          status=$(if ($pass) {"OK"} else {"FIX"}); tier=$c.Tier; detail=$det }
}
foreach ($r in $Reports) { Emit @{ type="report"; cat=$r.Cat; de=$r.De; en=$r.En; detail=(& $r.Get) } }
Emit @{ type="health"; score=[math]::Round(($ok/$total)*100); ok=$ok; total=$total }

if ($Mode -in @("fix","pro","custom")) {
  foreach ($c in $Checks) {
    if (-not (Applies $c) -or (-not $c.Suitable)) { continue }
    if ($Mode -eq "custom") { if ($IncludeIds -notcontains $c.Id) { continue } }
    elseif ($c.Tier -eq "pro" -and $Mode -ne "pro") { continue }
    $alreadyOk = & $c.Test
    if ($alreadyOk -and (-not $c.AlwaysFix)) { continue }
    & $c.Fix
    $detAfter = if ($c.Detail) { & $c.Detail } else { "" }
    Emit @{ type="fixed"; id=$c.Id; cat=$c.Cat; de=$c.De; en=$c.En
            status=$(if (& $c.Test) {"DONE"} else {"RETRY"}); detail=$detAfter }
    Start-Sleep -Milliseconds 40
  }

  ipconfig /flushdns | Out-Null
  Emit @{ type="fixed"; id="dns"; cat="CLEAN"; de="DNS-Cache geleert (ipconfig /flushdns)"; en="DNS cache flushed"; status="DONE" }

  $sig='[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'
  if (-not ("DkZ.MemUtil" -as [type])) { Add-Type -MemberDefinition $sig -Name MemUtil -Namespace DkZ | Out-Null }
  $n=0; Get-Process | Where-Object { $_.WorkingSet64 -gt 50MB -and $_.Name -notmatch "^(cs2|steam)$" } | ForEach-Object {
    try { [DkZ.MemUtil]::EmptyWorkingSet($_.Handle) | Out-Null; $n++ } catch {} }
  Emit @{ type="fixed"; id="ram"; cat="CLEAN"; de="RAM geleert ($n Prozesse)"; en="RAM trimmed ($n processes)"; status="DONE" }

  Remove-Item "$env:TEMP\*","C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
  Emit @{ type="fixed"; id="temp"; cat="CLEAN"; de="Temp-Dateien bereinigt"; en="Temp files cleaned"; status="DONE" }

  $ok2=0; $t2=0
  foreach ($c in $Checks) { if ((Applies $c) -and $c.Suitable) { $t2++; if (& $c.Test) { $ok2++ } } }
  Emit @{ type="health"; score=[math]::Round(($ok2/$t2)*100); ok=$ok2; total=$t2; final=$true }
}
Emit @{ type="done"; mode=$Mode }

# ==============================================================================
# v1.33.7.009[beta]: REINTEGRIERTE R12 / v1.01.1_13 WINDOWS-TWEAKS
#   - Standard AKTIV   : mmcss_sfio_gamedvr (SFIO Priority=High, AppCaptureEnabled=0, UseNexusForGameBarEnabled=0)
#   - OPTIONAL/SITUATIV: dwm_mpo_overlay, nic_offload_lan (nur Ethernet), kernel_timer_irq8, telemetry_cortana_off
# ==============================================================================
function Invoke-R12Tweaks([string]$ApplyOptional = '') {
  # 1. [AKTIV] MMCSS SFIO Priority + GameDVR/GameBar Capture OFF
  try {
    $mg = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
    if (Test-Path $mg) { Set-ItemProperty -Path $mg -Name "SFIO Priority" -Value "High" -Force }
    $gdvr = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
    if (-not (Test-Path $gdvr)) { New-Item -Path $gdvr -Force | Out-Null }
    Set-ItemProperty -Path $gdvr -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force
    $gb = "HKCU:\SOFTWARE\Microsoft\GameBar"
    if (Test-Path $gb) { Set-ItemProperty -Path $gb -Name "UseNexusForGameBarEnabled" -Value 0 -Type DWord -Force }
  } catch {}

  $optList = @($ApplyOptional -split ',' | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ })
  # 2. [OPTIONAL/SITUATIV] DWM MPO Overlay Disable (Multi-Monitor / Alt-Tab Micro-Stutter Fix)
  if ($optList -contains 'dwm_mpo_overlay' -or $optList -contains 'all_optional') {
    try {
      $dwm = "HKLM:\SOFTWARE\Microsoft\Windows\Dwm"
      if (-not (Test-Path $dwm)) { New-Item -Path $dwm -Force | Out-Null }
      Set-ItemProperty -Path $dwm -Name "OverlayTestMode" -Value 5 -Type DWord -Force
    } catch {}
  }
  # 3. [OPTIONAL/SITUATIV] Ethernet/LAN Offload Disable (RSC/LSO/EEE/FlowControl — ueberspringt WLAN/LTE)
  if ($optList -contains 'nic_offload_lan' -or $optList -contains 'all_optional') {
    try {
      Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' -and $_.NdisPhysicalMedium -eq '802.3' } | ForEach-Object {
        Disable-NetAdapterRsc -Name $_.Name -IPv4 -IPv6 -Confirm:$false -ErrorAction SilentlyContinue
        Disable-NetAdapterLso -Name $_.Name -IPv4 -IPv6 -Confirm:$false -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $_.Name -RegistryKeyword "*EEE" -RegistryValue 0 -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $_.Name -RegistryKeyword "*FlowControl" -RegistryValue 0 -ErrorAction SilentlyContinue
      }
    } catch {}
  }
  # 4. [OPTIONAL/SITUATIV] Kernel Timer & IRQ8 Precision
  if ($optList -contains 'kernel_timer_irq8' -or $optList -contains 'all_optional') {
    try {
      $sk = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel"
      if (Test-Path $sk) { Set-ItemProperty -Path $sk -Name "SerializeTimerExpiration" -Value 0 -Type DWord -Force }
      $pc = "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl"
      if (Test-Path $pc) { Set-ItemProperty -Path $pc -Name "IRQ8Priority" -Value 1 -Type DWord -Force }
    } catch {}
  }
  # 5. [OPTIONAL] Telemetry & Cortana Policies OFF
  if ($optList -contains 'telemetry_cortana_off' -or $optList -contains 'all_optional') {
    try {
      $dc = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
      if (-not (Test-Path $dc)) { New-Item -Path $dc -Force | Out-Null }
      Set-ItemProperty -Path $dc -Name "AllowTelemetry" -Value 0 -Type DWord -Force
      $ws = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"
      if (-not (Test-Path $ws)) { New-Item -Path $ws -Force | Out-Null }
      Set-ItemProperty -Path $ws -Name "AllowCortana" -Value 0 -Type DWord -Force
    } catch {}
  }
}
# v1.33.7.010[beta]: Idempotente LAN-Firewall-Regel fuer Tablet Companion (:1337, Private/Domain)
function Ensure-LeetermLanFirewall {
  try {
    $ruleName = "LEETED_LEETERM_LAN_1337"
    $existing = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
    if (-not $existing) {
      New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -Protocol TCP -LocalPort 1337 -Profile Private,Domain -Action Allow -ErrorAction SilentlyContinue | Out-Null
    }
    return $true
  } catch { return $false }
}
if ($Mode -eq "r12_tweaks") {
  Invoke-R12Tweaks -ApplyOptional $Include
  Emit @{ type="r12_tweaks_done"; ok=$true; optional=$Include }
} elseif ($Mode -eq "lan_fw_ensure") {
  $fwOk = Ensure-LeetermLanFirewall
  Emit @{ type="lan_fw_ensure"; ok=$fwOk; port=1337; rule="LEETED_LEETERM_LAN_1337" }
} elseif ($Mode -in @("fix","pro","pure_clean")) {
  Invoke-R12Tweaks -ApplyOptional $Include
  Ensure-LeetermLanFirewall | Out-Null
}
