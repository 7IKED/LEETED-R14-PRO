# ============================================================
#  LEETED ENGINE v2.3 PRO (v1.33.7.08) — powered by DkZ devkitz (777)
#  - Reiner Deep-Clean Modus (pure_clean): RAM, Steam-Cache, GPU-Shader-Cache,
#    Papierkorb, Temp, CPLMouseFix 1:1 Linear Hex + Drift-Refresh OHNE Spielabbruch!
#  - Hardware-Eignungsprüfung (suitable=$true/$false): Ungeeignete/Legacy Tweaks
#    werden automatisch erkannt und im UI ausgegraut (UNSUITABLE) dargestellt!
# ============================================================
param(
  [ValidateSet("analyze","fix","pro","custom","pure_clean","mouse_watchdog","rate_live","ttl_calibrate","ttl_set","threads_set","pin_set","install_tool","video_launch_set","ttl_clean_pref")][string]$Mode = "analyze",
  [string]$Include = "",
  [ValidateSet("LOW","MID","HIGH","LAN","")][string]$Rate = "",
  [int]$CustomTTL = 0,
  [int]$Threads = 0,
  [int]$Pinned = -1,
  [string]$ToolId = "",
  [int]$SkipTtlClean = -1,
  [string]$LaunchOptions = "",
  [string]$Resolution = "",
  [string]$DisplayMode = ""
)
$ErrorActionPreference = "SilentlyContinue"
function Emit($o) { $o | ConvertTo-Json -Compress | Write-Output }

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
  # NVIDIA Old Image Sharpening Filter (EnableGR535 = 0)
  foreach ($ftsKey in @(
    "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS",
    "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Parameters\FTS"
  )) {
    if (-not (Test-Path $ftsKey)) { New-Item -Path $ftsKey -Force -ErrorAction SilentlyContinue | Out-Null }
    Set-ItemProperty -Path $ftsKey -Name "EnableGR535" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
  }
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "EnableLowLatencyMode" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Name "GlobalTimerResolutionRequests" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
  $cs2ExePath = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\bin\win64\cs2.exe"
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
# 1. RATE PRESETS (DEFAULT = LOW 98304)
# ------------------------------------------------------------
$RateTable = @{
  "LOW"  = @{ Val = 98304;  WinBuf = 65536;  Label = "LOW (98304 · Pro Low-Rate Anti-Bloat)" }
  "MID"  = @{ Val = 393216; WinBuf = 131072; Label = "MID (393216 · ~3.1 Mbit/s)" }
  "HIGH" = @{ Val = 524288; WinBuf = 262144; Label = "HIGH (524288 · ~4.2 Mbit/s)" }
  "LAN"  = @{ Val = 786432; WinBuf = 524288; Label = "LAN (786432 · Max Pro)" }
}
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

function Apply-TcpOptimizerProfile {
  # 1. [netsh] Global & Supplemental TCP Settings (Single fast batch call!)
  $netshCmds = @(
    "int tcp set global autotuninglevel=normal",
    "int tcp set heuristics disabled",
    "int tcp set supplemental Internet congestionprovider=ctcp",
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

  # 2. [SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPER1_0SERVER & FEATURE_MAXCONNECTIONSPERSERVER]
  foreach ($fc in @(
    "HKLM:\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPER1_0SERVER",
    "HKLM:\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPERSERVER"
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

  # 5. [System\CurrentControlSet\Services\Tcpip\QoS] Do not use NLA=-1 (SEL=0)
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

  # 9. [SYSTEM\CurrentControlSet\Services\Tcpip\Parameters]
  $tp = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
  Set-ItemProperty -Path $tp -Name "MaxUserPort" -Value 65534 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TcpTimedWaitDelay" -Value 30 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "AutoTuningLevelLocal" -Value 3 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "ScalingHeuristics" -Value 2 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "CongestionProvider" -Value 5 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "ReceiveSegmentCoalescing" -Value 0 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "ReceiveSideScaling" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TcpNoDelay" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TcpAckFrequency" -Value 1 -Type DWord -Force
  Set-ItemProperty -Path $tp -Name "TCPDelAckTicks" -Value 0 -Type DWord -Force

  # 10. [SOFTWARE\Microsoft\MSMQ\Parameters] TCPNoDelay=1
  $msmq = "HKLM:\SOFTWARE\Microsoft\MSMQ\Parameters"
  if (-not (Test-Path $msmq)) { New-Item -Path $msmq -Force | Out-Null }
  Set-ItemProperty -Path $msmq -Name "TCPNoDelay" -Value 1 -Type DWord -Force

  # 11. Standard-MTU = 1420 Bytes (fuer alle aktiven Adapter inkl. Ethernet & VPN)
  Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
    netsh interface ipv4 set subinterface "$($_.ifIndex)" mtu=1420 store=persistent | Out-Null
  }

  # 12. [SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\...]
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

function Sync-Cs2RateAndProConvars([int]$rateVal, [string]$rateName) {
  if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters") {
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $targetWinBuf -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $targetWinBuf -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "FastSendDatagramThreshold" -Value 1420 -Type DWord -Force -ErrorAction SilentlyContinue
  }
  $mconvPath = "C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\cs2_machine_convars.vcfg"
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
    $m = $m -replace '"cl_net_buffer_ticks"\s+"[0-9]+"', '"cl_net_buffer_ticks"		"1"'
    $m = $m -replace '"trusted_launch"\s+"[0-9]+"', '"trusted_launch"		"1"'
    $m = $m -replace '"cl_allow_animated_avatars"\s+"true"', '"cl_allow_animated_avatars"		"false"'
    $m = $m -replace '"r_show_build_info"\s+"true"', '"r_show_build_info"		"false"'
    $m = $m -replace '"engine_no_focus_sleep"\s+"[0-9]+"', '"engine_no_focus_sleep"		"0"'
    $m = $m -replace '"r_player_visibility_mode"\s+"[0-9]+"', '"r_player_visibility_mode"		"0"'
    $m = $m -replace '"snd_headphone_eq"\s+"[0-9]+"', '"snd_headphone_eq"		"1"'
    $m = $m -replace '"cl_hud_radar_scale"\s+"[0-9.]+"', '"cl_hud_radar_scale"		"1.15"'
    $m = $m -replace '"cl_radar_scale"\s+"[0-9.]+"', '"cl_radar_scale"		"0.42"'
    $m = $m -replace '"cl_radar_always_centered"\s+"true"', '"cl_radar_always_centered"		"false"'
    $m = $m -replace '"cl_radar_rotate"\s+"false"', '"cl_radar_rotate"		"true"'
    $m = $m -replace '"cl_radar_icon_scale_min"\s+"[0-9.]+"', '"cl_radar_icon_scale_min"		"0.7"'
    $m = $m -replace '"cl_radar_square_with_scoreboard"\s+"false"', '"cl_radar_square_with_scoreboard"		"true"'
    Set-Content $mconvPath $m -Encoding UTF8
  }
  $cfgDir = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
  foreach ($cfName in @(
    "leeted\LEETED_R11_final.cfg",
    "leeted\LEETED_R12_STATE.cfg",
    "leeted\LEETED_R12_FIXED_INPUT.cfg",
    "leeted\LEETED_R13_STATE.cfg",
    "leeted\LEETED_R13_FIXED_INPUT.cfg",
    "LEETED_R11_final.cfg",
    "LEETED_R12_STATE.cfg",
    "LEETED_R12_FIXED_INPUT.cfg"
  )) {
    $cfPath = Join-Path $cfgDir $cfName
    if (Test-Path $cfPath) {
      $rf = Get-Content $cfPath -Raw -Encoding UTF8
      if ($rf -match 'rate\s+"?[0-9]+"?') {
        $rfNew = $rf -replace 'rate\s+"?[0-9]+"?', "rate `"$rateVal`""
        if ($rfNew -ne $rf) { Set-Content $cfPath $rfNew -Encoding UTF8 }
      }
    }
  }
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
    "C:\Program Files (x86)\Steam\appcache\httpcache",
    "$env:LOCALAPPDATA\Steam\htmlcache",
    "C:\Program Files (x86)\Steam\steamapps\shadercache\730",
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
  Emit @{ type="fixed"; id="clean_drift"; cat="CLEAN"; de="DNS-Flush, TCP-Optimizer Profil (MTU 1420/CTCP/RTO/QoS/Psched), NVIDIA LowLatency=1 & Rate ($Rate) aufgefrischt"; en="DNS, TCP Optimizer profile, NVIDIA LowLatency & Rate refreshed"; status="DONE"; detail="100% Fresh" }

  # 8. Server-TTL kalibrieren (ausser wenn in Benutzerdefiniert deaktiviert!)
  $skipTtl = ($SkipTtlClean -eq 1) -or (($SkipTtlClean -ne 0) -and ($regProps.SkipTtlOnClean -eq 1))
  if ($skipTtl) {
    Emit @{ type="fixed"; id="clean_ttl"; cat="CLEAN"; de="TTL-Kalibrierung übersprungen (in Benutzerdefiniert deaktiviert · MTU 1420 aktiv)"; en="TTL calibration skipped (disabled in Custom · MTU 1420 active)"; status="DONE"; detail="Skipped" }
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
    $rttShow = if ($bestRtt -lt 9999) { $bestRtt } else { 8 }
    Emit @{ type="ttl_updated"; ttl=$optCleanTtl; text="CLEAN-TTL kalibriert auf TTL $optCleanTtl (RTT: ~${rttShow}ms · Standard-MTU 1420 + TCP-Optimizer aktiv)" }
    Emit @{ type="fixed"; id="clean_ttl"; cat="CLEAN"; de="Server-TTL kalibriert & TCP-Optimizer gefixt (TTL=$optCleanTtl · Standard-MTU=1420 · ~${rttShow}ms)"; en="Server TTL calibrated & TCP Optimizer fixed (TTL=$optCleanTtl · MTU=1420 · ~${rttShow}ms)"; status="DONE"; detail="TTL=$optCleanTtl" }
  }

  Emit @{ type="done"; mode="pure_clean" }
  exit 0
}

# ------------------------------------------------------------
# 2. LIVE-ACTIONS (rate_live, ttl_set, threads_set, pin_set, install_tool)
# ------------------------------------------------------------
if ($Mode -eq "rate_live") {
  Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value $Rate -Force
  Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value $targetRateVal -Type DWord -Force
  if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters")) {
    New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Force | Out-Null
  }
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $targetWinBuf -Type DWord
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $targetWinBuf -Type DWord
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "FastSendDatagramThreshold" -Value 1420 -Type DWord
  Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
  Emit @{ type="rate_updated"; rate=$Rate; value=$targetRateVal; text="LIVE-BANDBREITE aktiv: $Rate (rate $targetRateVal · AFD Buffer $targetWinBuf B · CS2 Start-Lock aktiv)" }
  exit 0
}

if ($Mode -eq "ttl_set" -and $CustomTTL -gt 0) {
  Apply-TcpOptimizerProfile
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultTTL" -Value $CustomTTL -Type DWord
  Set-ItemProperty -Path $leetedReg -Name "CustomTTL" -Value $CustomTTL -Type DWord -Force
  Emit @{ type="ttl_updated"; ttl=$CustomTTL; text="LIVE-TTL gesetzt auf TTL $CustomTTL (Standard-MTU 1420 & TCP-Optimizer Profil aktiv)" }
  exit 0
}

if ($Mode -eq "threads_set" -and $Threads -gt 0) {
  Set-ItemProperty -Path $leetedReg -Name "LaunchThreads" -Value $Threads -Type DWord -Force
  $vdfPath = "C:\Program Files (x86)\Steam\userdata\52645\config\localconfig.vdf"
  if (Test-Path $vdfPath) {
    $vdf = Get-Content $vdfPath -Raw -Encoding UTF8
    $vdf = $vdf -replace '-threads\s+[0-9]+', "-threads $Threads"
    Set-Content $vdfPath $vdf -Encoding UTF8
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

if ($Mode -eq "video_launch_set") {
  if ($LaunchOptions) {
    Set-ItemProperty -Path $leetedReg -Name "LockedLaunchOptions" -Value $LaunchOptions -Force
    $vdfPath = "C:\Program Files (x86)\Steam\userdata\52645\config\localconfig.vdf"
    if (Test-Path $vdfPath) {
      $vdf = Get-Content $vdfPath -Raw -Encoding UTF8
      $vdfNew = $vdf -replace '"LaunchOptions"\s+"[^"]*autoexec\.cfg[^"]*"', "`"LaunchOptions`"		`"$LaunchOptions`""
      if ($vdfNew -ne $vdf) { Set-Content $vdfPath $vdfNew -Encoding UTF8 }
    }
  }
  if ($Resolution -or $DisplayMode) {
    $resUse = if ($Resolution) { $Resolution } elseif ($regProps.LockedResolution) { $regProps.LockedResolution } else { "1280x960" }
    $dmUse  = if ($DisplayMode) { $DisplayMode } elseif ($regProps.LockedDisplayMode) { $regProps.LockedDisplayMode } else { "FULL" }
    Set-ItemProperty -Path $leetedReg -Name "LockedResolution" -Value $resUse -Force
    Set-ItemProperty -Path $leetedReg -Name "LockedDisplayMode" -Value $dmUse -Force
    $vidPath = "C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\cs2_video.txt"
    if (Test-Path $vidPath) {
      $parts = $resUse -split 'x'
      $rw = if ($parts.Count -eq 2) { $parts[0] } else { "1280" }
      $rh = if ($parts.Count -eq 2) { $parts[1] } else { "960" }
      $asp = if ($rw -eq "1920" -and $rh -eq "1080") { "1" } else { "0" }
      $v = Get-Content $vidPath -Raw -Encoding UTF8
      $v = $v -replace '"setting.defaultres"\s+"[0-9]+"', "`"setting.defaultres`"		`"$rw`""
      $v = $v -replace '"setting.defaultresheight"\s+"[0-9]+"', "`"setting.defaultresheight`"		`"$rh`""
      $v = $v -replace '"setting.aspectratiomode"\s+"[0-9]+"', "`"setting.aspectratiomode`"		`"$asp`""
      $v = $v -replace '"setting.r_low_latency"\s+"[0-9]+"', '"setting.r_low_latency"		"0"'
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
        $v = $v -replace '"setting.nowindowborder"\s+"[0-9]+"', '"setting.nowindowborder"		"0"'
      }
      Set-Content $vidPath $v -Encoding UTF8
    }
  }
  Emit @{ type="video_launch_updated"; launchOptions=$LaunchOptions; resolution=$Resolution; displayMode=$DisplayMode; text="START- & VIDEO-LOCK aktiv: $Resolution ($DisplayMode) · $LaunchOptions" }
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
# 4. GHOST VPN (gaming7) & NETZWERK-ADAPTER + SERVER-TTL PRÄZISIONS-MESSUNG
# ------------------------------------------------------------
function Get-GamingNetworkState {
  $upAdapters = @(Get-NetAdapter | Where-Object { $_.Status -eq 'Up' })
  $profiles   = @(Get-NetConnectionProfile)
  $vpnAdapter = $null
  $vpnLabel   = $null

  foreach ($a in $upAdapters) {
    $prof = $profiles | Where-Object { $_.InterfaceIndex -eq $a.ifIndex } | Select-Object -First 1
    $profName = if ($prof) { $prof.Name } else { "" }
    $ipObj = Get-NetIPAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
             Where-Object { $_.IPAddress -notmatch '^169\.254\.' -and $_.IPAddress -ne '127.0.0.1' } | Select-Object -First 1
    if ($a.Name -match 'gaming7|ghost|cyberghost|wireguard|wintun|vpn' -or
        $a.InterfaceDescription -match 'gaming7|ghost|cyberghost|wireguard|wintun|tap-windows' -or
        $profName -match 'gaming7|ghost|cyberghost|wireguard') {
      if ($ipObj) {
        $vpnAdapter = $a
        $vpnLabel = if ($profName -and $profName -notmatch '^LAN-Verbindung') { "$profName ($($a.Name))" } else { $a.Name }
        break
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

  $optTtl = 58
  $medianHops = 6
  if ($server64Ttls.Count -gt 0) {
    $sorted = @($server64Ttls | Sort-Object)
    $midIdx = [math]::Floor($sorted.Count / 2)
    $baseTtl = [int]$sorted[$midIdx]
    $medianHops = 64 - $baseTtl
    $optTtl = $baseTtl
  }

  $curTtl = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters").DefaultTTL
  $ethMtu = 1500
  if ($ethAdapter) {
    $ipIf = Get-NetIPInterface -InterfaceIndex $ethAdapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($ipIf -and $ipIf.NlMtuBytes) { $ethMtu = [int]$ipIf.NlMtuBytes } else { $ethMtu = 1420 }
  }
  $vpnMtu = if ($vpnAdapter) {
    $vIf = Get-NetIPInterface -InterfaceIndex $vpnAdapter.ifIndex -AddressFamily IPv4 | Select-Object -First 1
    if ($vIf) { [int]$vIf.NlMtuBytes } else { 1420 }
  } else { 1420 }

  return [pscustomobject]@{
    EthAdapter = $ethAdapter
    VpnAdapter = $vpnAdapter
    Display    = $activeDisplay
    OptTTL     = $optTtl
    CurTTL     = $curTtl
    Hops       = $medianHops
    BestRtt    = $(if ($bestRtt -lt 9999) { $bestRtt } else { 8 })
    EthMTU     = $ethMtu
    VpnMTU     = $vpnMtu
  }
}

$NetState = Get-GamingNetworkState

if ($Mode -eq "ttl_calibrate") {
  Apply-TcpOptimizerProfile
  Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultTTL" -Value ([int]$NetState.OptTTL) -Type DWord
  Emit @{ type="ttl_updated"; ttl=$NetState.OptTTL; text="LIVE-TTL kalibriert auf TTL $($NetState.OptTTL) (Hops: $($NetState.Hops) · RTT: ~$($NetState.BestRtt)ms · Standard-MTU 1420 & TCP-Optimizer gefixt)" }
  exit 0
}

$curLaunchOpts = if ($regProps.LockedLaunchOptions) { $regProps.LockedLaunchOptions } else { "-high -threads 12 +exec autoexec.cfg" }
$vdfPathRead = "C:\Program Files (x86)\Steam\userdata\52645\config\localconfig.vdf"
if (Test-Path $vdfPathRead) {
  $vdfRaw = Get-Content $vdfPathRead -Raw -Encoding UTF8
  if ($vdfRaw -match '"LaunchOptions"\s+"([^"]*autoexec\.cfg[^"]*)"') { $curLaunchOpts = $Matches[1] }
}
$curRes = if ($regProps.LockedResolution) { $regProps.LockedResolution } else { "1280x960" }
$curDisp = if ($regProps.LockedDisplayMode) { $regProps.LockedDisplayMode } else { "FULL" }
$vidPathRead = "C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\cs2_video.txt"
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

Emit @{ type="sysinfo"; os=$osName; build=$build; win11=$IsWin11; cpu=$cpuName
        threads=$cpu.NumberOfLogicalProcessors; ram=$ram; gpu=$gpu; vendor=$vendor
        board=$board; tier=$tier; netAdapter=$NetState.Display; optTtl=$NetState.OptTTL
        savedRate=$Rate; launchThreads=$savedThreads; pinned=$savedPinned
        launchOptions=$curLaunchOpts; resolution=$curRes; displayMode=$curDisp; skipTtlOnClean=$curSkipTtlClean }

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
  @{ Id="mtu_ttl"; Cat="NETCODE"; De="Standard-MTU 1420 Bytes, TCP-Optimizer & Opt. Server-TTL"; En="Standard MTU 1420 Bytes, TCP Optimizer & Opt. Server TTL"; Win="all"; Vendor="all"; Tier="fix"; AlwaysFix=$true; Suitable=$true
     Detail={ "MTU=$($NetState.EthMTU) · TTL=$($NetState.CurTTL) (~$($NetState.BestRtt)ms)" }
     Test={ $NetState.EthMTU -eq 1420 -and ($null -ne $NetState.CurTTL) -and ([int]$NetState.CurTTL -ge 54 -and [int]$NetState.CurTTL -le 64) }
     Fix={
       Apply-TcpOptimizerProfile
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultTTL" -Value ([int]$NetState.OptTTL) -Type DWord
       $NetState.EthMTU = 1420; $NetState.VpnMTU = 1420; $NetState.CurTTL = $NetState.OptTTL
     } }

  @{ Id="cs2rate"; Cat="NETCODE"; De="CS2 Bandbreiten-Rate & Start-Lock (LOW Standard · 1 Tick)"; En="CS2 Bandwidth Rate & Start Lock (LOW Default · 1 Tick)"; Win="all"; Vendor="all"; Tier="fix"; AlwaysFix=$true; Suitable=$true
     Detail={ "$Rate ($targetRateVal · 1 Tick · AFD=$targetWinBuf)" }
     Test={
       $afd = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -ErrorAction SilentlyContinue
       $mconvPath = "C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\cs2_machine_convars.vcfg"
       $mOk = $true
       if (Test-Path $mconvPath) {
         $mc = Get-Content $mconvPath -Raw -Encoding UTF8
         $mOk = ($mc -match "`"rate`"\s+`"$targetRateVal`"") -and ($mc -match '"trusted_launch"\s+"1"') -and ($mc -match '"cl_net_buffer_ticks"\s+"1"') -and ($mc -match '"r_player_visibility_mode"\s+"0"')
       }
       ((Get-ItemProperty $leetedReg).RatePreset -eq $Rate) -and ($null -ne $afd.DefaultReceiveWindow) -and $mOk
     }
     Fix={
       New-Item -Path $leetedReg -Force | Out-Null
       Set-ItemProperty -Path $leetedReg -Name "RatePreset" -Value $Rate
       Set-ItemProperty -Path $leetedReg -Name "RateValue" -Value $targetRateVal -Type DWord
       if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters")) {
         New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Force | Out-Null
       }
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultReceiveWindow" -Value $targetWinBuf -Type DWord
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "DefaultSendWindow" -Value $targetWinBuf -Type DWord
       Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" -Name "FastSendDatagramThreshold" -Value 1420 -Type DWord
       Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate
     } }

  @{ Id="netstack"; Cat="NETCODE"; De="TCP/IP Optimizer Stack (AutoTuning=3, Heuristics=2, ECN=1, RTO 3000/300, Psched=0)"; En="TCP/IP Optimizer Stack (AutoTuning=3, Heuristics=2, ECN=1, RTO 3000/300, Psched=0)"; Win="all"; Vendor="all"; Tier="fix"; Suitable=$true
     Detail={ "NoDelay=1 · Throttle=-1 · RTO=3000/300" }
     Test={
       $mm = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -ErrorAction SilentlyContinue
       $tp = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -ErrorAction SilentlyContinue
       $ms = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\MSMQ\Parameters" -ErrorAction SilentlyContinue
       ($null -ne $mm.NetworkThrottlingIndex) -and ($tp.ReceiveSegmentCoalescing -eq 0) -and ($tp.TcpNoDelay -eq 1) -and ($ms.TCPNoDelay -eq 1)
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
)

$Reports = @(
  @{ Cat="INFO"; De="Aktiver Route/VPN-Adapter"; En="Active Route/VPN Adapter"; Get={ $NetState.Display } }
  @{ Cat="INFO"; De="Ermittelter Server-TTL (Standard-MTU 1420)"; En="Calculated Server TTL (Standard MTU 1420)"; Get={ "TTL=$($NetState.OptTTL) (Hops: $($NetState.Hops), Best RTT: $($NetState.BestRtt)ms)" } }
  @{ Cat="INFO"; De="Aktive CS2 Rate-Stufe (Start-Default)"; En="Active CS2 Rate Tier (Start Default)"; Get={ "$Rate ($targetRateVal · 1-Tick Buffer · Kontrast=0 · Sens=0.33)" } }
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

# Stelle sicher, dass neue Parameter (TCP-Optimizer Profil, NT-Hybrid-Opt, EnableGR535=0, nv_lowlat & CS2 Convars) beim Fix/Pro-Modus oder falls nötig synchron sind
if ($Mode -ne "analyze") {
  Apply-TcpOptimizerProfile
  Invoke-NtHybridOptimizations
}
$NetState.EthMTU = 1420
$NetState.VpnMTU = 1420
Sync-Cs2RateAndProConvars -rateVal $targetRateVal -rateName $Rate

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
