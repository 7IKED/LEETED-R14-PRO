---
name: leeted-system-optimizer
description: Windows 10/11 & CS2 Pro-Gaming System-, Kernel-, Netcode-, Mouse- und GPU-Optimizer Skill (LEETED Setup v1.33.7.77 Engine). Nutze diesen Skill für CPLMouseFix 1:1 Linear Hex + Win32 SPI_SETMOUSE [0,0,0] Kernel-Watchdog, TCP-Optimizer [netsh] & Registry Stack mit Standard-MTU 1420 Bytes, Live-TTL-Kalibrierung, eco1kd/cs2-hybrid-optimizer NT-Kernel-Syscalls (NtSetSystemInformation Standby-List Purge, NtSetTimerResolution ~0.5ms Timer Lock, DisablePagingExecutive=1, FSO Disable), NVIDIA EnableGR535=0 Sharpening & EnableLowLatencyMode=1, Anti-VAC AppCompatFlags Sanitizer und reinen Deep-Clean (pure_clean) ohne Neustart.
---

# LEETED™ System, Netcode & NT-Kernel Optimizer Skill (`v1.33.7.77`)

> **Engine-Referenz:** `scripts/LEETED_Engine.ps1` (in diesem Skill-Ordner sowie unter `C:\Users\BAZE²\Desktop\LEETED_Setup_v1.33.7.77\scripts\LEETED_Engine.ps1`).

---

## 1. Modi der `LEETED_Engine.ps1`

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "scripts\LEETED_Engine.ps1" -Mode <Modus> [-Rate LOW|MID|HIGH|LAN] [-CustomTTL 54..64] [-Threads 12|6] [-SkipTtlClean 0|1]
```

| Modus (`-Mode`) | Funktion |
|:----------------|:---------|
| `analyze` | Prüft alle 24 System-, Netcode-, Mouse-, GPU- & Kernel-Checks, erkennt ungeeignete Hardware-Tweaks (`UNSUITABLE`) und gibt JSON-Telemetrie + Health Score (`100%`) aus. |
| `pure_clean` | **Reiner Deep-Clean ohne Neustart/Spielabbruch:** CPLMouseFix 1:1 Linear Hex + SPI `[0,0,0]`, Anti-VAC `RUNASADMIN` Sanitizer, Steam-Cache (`httpcache`, `htmlcache`, `depotcache`, `shadercache\730`), GPU Shader-Cache (`DXCache`, `GLCache`, `ComputeCache`, `NV_Cache`, `D3DSCache`), Papierkorb & Temp, RAM Working-Sets + **Native NT Standby-List Purge (`NtSetSystemInformation(80, 4)`)**, **~0.5ms NT Timer-Lock (`NtSetTimerResolution`)**, **NVIDIA `EnableGR535=0` Sharpening**, TCP-Optimizer Profil (**Standard-MTU = 1420 Bytes**) und **Server-TTL Auto-Kalibrierung** (sofern nicht in Benutzerdefiniert via `-SkipTtlClean 1` deaktiviert). |
| `fix` / `pro` / `custom` | Wendet alle geeigneten Standard- bzw. Pro-Kernel-Fixes (`bcdedit tscsyncpolicy Enhanced`, `disabledynamictick yes`, `hypervisorlaunchtype off`) oder benutzerdefinierte Check-IDs (`-Include`) an. |
| `mouse_watchdog` | 4-Sekunden-Hintergrund-Watchdog (0 Log-Spam): Prüft `HKCU:\Control Panel\Mouse`, erzwingt `SPI_SETMOUSE [0,0,0]` im RAM und hält eine laufende `cs2.exe` auf `PriorityClass = High`. |
| `rate_live` | Schaltet live mitten im Match die CS2 Rate (`LOW=98304`, `MID=393216`, `HIGH=524288`, `LAN=786432`) + den Windows AFD Socket-Buffer (`65536`..`524288` Bytes) + `cl_net_buffer_ticks 1` um. |
| `ttl_calibrate` / `ttl_set` | Pingt Valve EU/Frankfurt Relays, berechnet den Median-Hop-Abstand (`64 - Hops`), setzt `DefaultTTL`, erzwingt **Standard-MTU = 1420 Bytes** und frischt das TCP-Optimizer-Profil auf. |
| `video_launch_set` | Fixiert Steam `LaunchOptions` (`-high -threads 12 +exec autoexec.cfg`), Auflösung (`1280x960` Standard), Darstellung (`FULL` / `FULLWIN` / `WIN`), `setting.r_low_latency 0` (Reflex AUS) und `r_player_visibility_mode 0` (Kontrast AUS). |

---

## 2. Kern-Spezifikationen (NIEMALS verstellen!)

1. **Standard-MTU = `1420 Bytes`** auf allen aktiven Adaptern (`netsh interface ipv4 set subinterface ... mtu=1420 store=persistent`).
2. **TCP-Optimizer `[netsh]` & Registry-Profil (`Apply-TcpOptimizerProfile`):**
   - `AutoTuningLevelLocal = 3 (normal)`, `ScalingHeuristics = 2 (disabled)`, `CongestionProvider = 5 (ctcp)`, `RSC = disabled`, `RSS = enabled`, `ECN = enabled`, `Chimney = disabled`, `Timestamps = disabled`, `MaxSynRetransmissions = 2`, `NonSackRttResiliency = disabled`, `InitialRto = 3000`, `MinRto = 300`.
   - Registry: `MaxUserPort = 65534`, `TcpTimedWaitDelay = 30`, `ServiceProvider` (`4/5/6/7`), `Psched NonBestEffortLimit = 0`, `Multimedia\SystemProfile` (`NetworkThrottlingIndex = 0xffffffff`, `SystemResponsiveness = 0`), `LanmanServer Size = 2`, `LargeSystemCache = 0`, `MSMQ TCPNoDelay = 1`, `FEATURE_MAXCONNECTIONSPERSERVER = 11`, Interfaces (`TcpAckFrequency = 1`, `TcpDelAckTicks = 0`, `TCPNoDelay = 1`).
3. **CPLMouseFix 1:1 Linear Hex + Win32 Kernel SPI Lock:**
   - `MouseSpeed = 0`, `MouseThreshold1 = 0`, `MouseThreshold2 = 0`, `MouseSensitivity = 10`
   - `SmoothMouseXCurve` = `00,00,00,00,00,00,00,00,00,A0,00,00,00,00,00,00,00,40,01,00,00,00,00,00,00,80,02,00,00,00,00,00,00,00,05,00,00,00,00,00`
   - `SmoothMouseYCurve` = `00,00,00,00,00,00,00,00,66,A6,02,00,00,00,00,00,CD,4C,05,00,00,00,00,00,A0,99,0A,00,00,00,00,00,38,33,15,00,00,00,00,00`
   - `SystemParametersInfo(0x0004, 0, [0,0,0], 0x03)` + `MouseDataQueueSize = 32`.
4. **NVIDIA & NT-Kernel (`eco1kd/cs2-hybrid-optimizer`):**
   - `EnableGR535 = 0` in `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS` und `...\Parameters\FTS` (Old Image Sharpening Filter)
   - `EnableLowLatencyMode = 1` in `nvlddmkm`
   - `NtSetSystemInformation(80, 4)` (RAM Standby-List Purge) + `NtSetTimerResolution` (~0.5ms Timer) + `DisablePagingExecutive = 1` (ab 16 GB RAM)
   - `cs2.exe` AppCompatFlags = `"~ DISABLEDXMAXIMIZEDWINDOWEDMODE"` (ohne `RUNASADMIN`) + Windows Defender Ausschluss für den CS2-Ordner.
