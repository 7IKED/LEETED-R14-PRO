# LEETED™ R12 PRO & LEETED SETUP v1.33.7.07/.08 — Optimierte Default-Einstellungen

> **Stand:** 2026-11-21 · **Owner:** 777 · **Health Score:** 100 % (`24 / 24 OK`)
> **Zweck:** Vollständige Referenz aller gemeinsam optimierten und fixierten Standard-Einstellungen (CS2 In-Game, Binds, Crosshairs, Video, Launch Options, TCP-Optimizer, Mouse 1:1 Kernel-Lock, NVIDIA & NT-Kernel).

---

## 1. 🖥️ CS2 Video, Grafik & Steam-Startoptionen (Fixierter Standard)

### Steam Launch Options (`localconfig.vdf` — AppID 730)
```ini
-high -threads 12 +exec autoexec.cfg
```
- **Darstellungsmodus (Standard):** `FULL` (Exklusives Vollbild via `cs2_video.txt`, optional umschaltbar auf `FENSTER FULL` / `-windowed -noborder` oder `FENSTER` / `-windowed`)
- **Optionale Start-Flags im UI unten rechts zuschaltbar:** `-freq 999`, `-novid`

### Grafik- & Video-Defaults (`cs2_video.txt` & Convars)

| Einstellung | CVar / Key | Optimierter Default-Wert | Beschreibung |
|:------------|:-----------|:-------------------------|:-------------|
| **Auflösung** | `setting.defaultres` × `defaultresheight` | **`1280 × 960`** | **4:3 Stretched** (`setting.aspectratiomode "0"`) |
| **Bildwiederholrate** | `setting.refreshrate_numerator / denominator` | **`144 Hz`** (`143996 / 1000`) | BenQ 143/144 Hz Gaming-Modus |
| **Anzeigemodus** | `setting.fullscreen` | **`1` (Vollbild)** | `coop_fullscreen "0"`, `nowindowborder "0"` |
| **NVIDIA Reflex** | `setting.r_low_latency` | **`0` (DEAKTIVIERT / OFF)** | Kein Reflex-Overhead / konstante Frametimes |
| **Spielerkontrast verstärken** | `r_player_visibility_mode` | **`0` (DEAKTIVIERT / OFF)** | Keine Kontrast-Korrektur / kein Halo-Filter |
| **VSync** | `setting.mat_vsync` | **`0` (AUS)** | Minimaler Input-Lag |
| **Anti-Aliasing** | `setting.r_csgo_cmaa_enable` / `msaa_samples` | **`CMAA2`** (`1` / `0`) | Scharfe Kanten ohne MSAA-FPS-Verlust |
| **Globale Schattenqualität** | `setting.videocfg_shadow_quality` | **`2` (HOCH)** | Alle dynamischen Spielerschatten sichtbar |
| **Dynamische Schatten** | `setting.videocfg_dynamic_shadows` | **`1` (ALLE SCHATTEN)** | Wichtig für Vorwarnung an Ecken |
| **Modell-/Texturdetails** | `setting.videocfg_texture_detail` | **`2` (HOCH)** | + `r_texturefilteringquality "1"` (Trilinear) |
| **Shader- & Partikeldetails** | `shaderquality` / `videocfg_particle_detail` | **`0` (NIEDRIG)** | Maximale Sicht durch Molotovs/HE-Rauch |
| **Umgebungsverdeckung (AO)** | `setting.videocfg_ao_detail` | **`0` (DEAKTIVIERT)** | Klare Ecken ohne künstliche Abdunklung |
| **Hoher Farbkontrast (HDR)** | `setting.videocfg_hdr_detail` | **`3` (LEISTUNG)** | Performance-HDR ohne Körnung |
| **FidelityFX Super Resolution** | `setting.videocfg_fsr_detail` | **`0` (DEAKTIVIERT / NATIVE)** | Höchste Bildschärfe (100 % Render-Scale) |
| **FPS-Limit** | `fps_max` / `fps_max_ui` | **`999`** / **`0`** | Uncapped In-Game & Menü |
| **Client-Tick Low-Latency** | `engine_low_latency_sleep_after_client_tick` | **`true`** | Sub-Tick Frame-Pacing Glättung |
| **Animierte Avatare & Build-Info** | `cl_allow_animated_avatars` / `r_show_build_info` | **`false`** / **`false`** | Kein Panorama-UI-Jitter im Match |

---

## 2. 🎯 Sensitivität (4 Stufen `0`–`3` auf Taste `J`) & SPACE Y-Scale

- **Start-Standard beim Laden:** **Stufe `1` (`sensitivity 0.33`)** + **`sensitivity_y_scale 1.5`**
- **Taste `J` (`bind "j" "+sens_j"` / `scancode13`):**
  - **Drücken & Halten (`+sens_j`):** Schaltet eine Stufe weiter (`1 -> 2 -> 3 -> 0 -> 1`), **öffnet die Konsole** (`showconsole`) und gibt den aktiven Modus + `sensitivity` + `sensitivity_y_scale` aus.
  - **Loslassen (`-sens_j`):** **Schließt die Konsole** (`hideconsole`) sofort wieder.

| Stufe | Alias | Horizontale Sens (`sensitivity`) | Vertikale Y-Scale (`sensitivity_y_scale`) | Verhalten bei `SPACE` gehalten (`+qys`) |
|:------|:------|:---------------------------------|:------------------------------------------|:----------------------------------------|
| **Stufe 0** | `sensmode0` | **`0.25`** (Fest) | `1.5` (Normal) ➔ **`2.0`** (`SPACE`) | Sens bleibt `0.25`, Y-Scale geht auf `2.0` |
| **Stufe 1 (Standard)** | `sensmode1` | **`0.33`** (Fest — **Startwert**) | `1.5` (Normal) ➔ **`2.0`** (`SPACE`) | Sens bleibt `0.33`, Y-Scale geht auf `2.0` |
| **Stufe 2** | `sensmode2` | **`0.50`** (Fest) | `1.5` (Normal) ➔ **`2.0`** (`SPACE`) | Sens bleibt `0.50`, Y-Scale geht auf `2.0` |
| **Stufe 3 (Hybrid)** | `sensmode3` | **`0.25`** (Normal) ➔ **`0.33`** (`SPACE`) | `1.5` (Normal) ➔ **`2.0`** (`SPACE`) | Beim Halten von `SPACE` Sens `0.33` + Y-Scale `2.0`, beim Loslassen `0.25` + `1.5` |

---

## 3. ➕ Crosshairs (`STANDART` & `ATTAX` Transparent Rot)

| Profil | Alias | Sharecode | Farbe & Alpha | Eigenschaften |
|:-------|:------|:----------|:--------------|:--------------|
| **STANDART (Normal/Idle)** | `crossuser` | `CSO3bDeu5kO3zBOdwTqiRTP25FsP3OOMwW978HP778C6Xm` | **Hellgrün/Gelbgrün** (`R=173, G=242, B=76, A=252`) + weiße Outline (`A=64`) | Style 3, Punkt (`dot 1`), T-Form (`t 1`), Dicke `1`, Gap `1`, Recoil `0` |
| **ATTAX (Beim Schießen `MOUSE1`)** | `attaxuser` | `CSGcFGnuXLrFSMaUSh2QANX6eoLhcMbYzYSTyhpNfyXdxJ` | **Transparent Rot** (`cl_crosshaircolor 5`, `R=255, G=0, B=0, A=64`) + schwarze Outline (`A=64`) | Style 7 (Dynamisch), Follow Recoil `1`, T-Form (`t 1`), Dicke `2`, Gap `8`, kein Punkt (`dot 0`) |

---

## 4. 📡 Radar-Standard & Radarzoom (`TAB` / `T`)

### Standard-Radar (Startwert & Rückstellwert `radarzoom_off` beim Loslassen)
```javascript
cl_hud_radar_scale 1.15           // Radar-HUD groesser (0.8 - 1.3)
cl_radar_scale 0.42               // Zoom raus = mehr Karte sichtbar
cl_radar_always_centered 0        // Nicht auf Spieler zentriert = ganze Map nutzbar
cl_radar_rotate 1                 // Radar dreht mit Blickrichtung
cl_radar_icon_scale_min 0.7       // Spieler-Icons gut lesbar
cl_radar_square_with_scoreboard 1 // Eckiges Radar bei offenem Scoreboard
```

### Radarzoom beim Halten von `TAB` oder `T` (`radarzoom_on`)
```javascript
cl_hud_radar_scale 1.3            // Maximale HUD-Radar-Groesse beim Halten
cl_radar_scale 1                  // Nah-Zoom auf 1.0
cl_radar_always_centered 1        // Auf Spieler zentriert waehrend Zoom
cl_radar_rotate 1                 // Dreht mit Blickrichtung
cl_radar_icon_scale_min 0.7       // Spieler-Icons gut lesbar
cl_radar_square_with_scoreboard 1 // Eckig bei Scoreboard
```
*(Zusätzlich beim Halten von `TAB`/`T`: HUD-Farbe wechselt auf Spielerfarbe `12`, Master-Volume senkt sich auf `0.22` / VoIP auf `0.11` für beste Schritte-/Call-Ortung; beim Loslassen sofort zurück auf Weiß `1`, Volume `0.33` und Radar-Standard `1.15 / 0.42`.)*

---

## 5. ⌨️ Tastenbelegungen & Spezial-Mechaniken (R11/R12)

| Taste | Scancode | Funktion & Verhalten |
|:------|:---------|:---------------------|
| **`E`** | `scancode8` | **`+use_buy` (1:1 Original aus R11 `LEETED_R10_HOLD.cfg`):** Öffnet Türen / entschärft Bombe / hebt Waffen auf (`+use`), öffnet in der Buyzone das Hauptkaufmenü (`bm_open_main`), zeigt Utility-Vorschau und wechselt beim Loslassen (`r10_use_end`) automatisch zurück auf deine beste Waffe (`best_weapon`: Gewehr ➔ sonst Pistole). |
| **`B`** | `scancode5` | **`+buy` (`+jump;buymenu` / `-jump`):** Springt im Spiel und öffnet in der Buyzone einfach das Kaufmenü (`buymenu`), ohne `+`/`-` Radial-Lock und ohne `E` zu blockieren. |
| **`Num -` (Minus)** | `scancode86` / `kp_minus` | **`toggleconsole`:** Öffnet und schließt zuverlässig die Entwicklerkonsole. |
| **`STRG` & `MOUSE3`** | `scancode224` / `mouse3` | **`+ctrl_duck` / `-ctrl_duck`:** Direktes `+duck` / `-duck` als allererstes Token (100 % kein Hängenbleiben im Ducken in Source 2) + Volume-Ducking. |
| **`SHIFT`** | `scancode225` | **`+speed` / `-speed`:** Direktes `+sprint` / `-sprint` (Schleichen) + Sound-Fokus. |
| **`SPACE`** | `scancode44` | **`+qys` / `-qys`:** Y-Scale auf `2.0`, HUD-Farbe Rot (`6`), Mausrad-Unten (`mwheeldown`) auf `+jump`, schaltet Ingame-Voice auf `K` stumm (damit `K` während `SPACE` frei für Discord-PTT ist) und schaltet beim Loslassen View-Weapon (`-lookatweapon`) aus + Y-Scale zurück auf `1.5`. |
| **`K`** | `scancode14` | **`+r11_k`:** Ohne `SPACE` direktes Ingame-Voice (`+voicerecord`); während `SPACE` gehalten wird im Spiel stummgeschaltet für Discord-PTT. |
| **`V` / `ALT + V`** | `scancode25` | **`+voice_key`:** Normales Ingame-Voice; zusammen mit `ALT` wird **Clutch-Mode** (`cl_clutch_mode 1`) aktiviert. |
| **`Mausrad Hoch`** | `mwheelup` | **`+mwup_reload`:** Schaltet immer View-Weapon (`-lookatweapon; look0`) aus und lädt nach (`+reload`). |
| **`Taste 1` / `Taste 2`** | `scancode30` / `scancode31` | **`slot1` (Gewehr)** / **`slot2` (Pistole):** Immer rechte Hand (`hand>`) und bei Pistole garantiert kein View-Weapon (`-lookatweapon; look0`). |
| **`Taste 3`** | `scancode32` | **`r11_gnext` (3er-Granaten-Zyklus mit Inspect `look1`):** `1. Smoke (slot8)` ➔ `2. HE (slot6)` ➔ `3. Flash (slot7)`. |
| **`Taste 4`** | `scancode33` | **`r12_g4next` (2er-Zyklus mit Inspect `look1`):** `1. HE (slot6)` ➔ `2. Molotov/Incendiary (slot10)`. |
| **`Taste 0` (oben)** | `scancode39` | **`+item_0`:** Kauft/zieht **Decoy (`slot9`)** mit Inspect (`look1`) beim Halten, behält Decoy ohne Inspect beim Loslassen in der Hand. |
| **`Num 0` (`KP_0`)** | `scancode98` | **`+flash_supply`:** Allein gedrückt & losgelassen = Flash kaufen & für Team droppen. Gedrückt gehalten + Numpad-Kaufwahl (`KP_1`–`KP_9`) = Waffe direkt für Teamkollegen kaufen & fallen lassen (Auto-Drop). |
| **`CapsLock`** | `scancode58` | **`+dropbomb`:** Hält Bombe (`slot5` / Fallback-Utility) mit Inspect (`+lookatweapon`) in der Vorschau und wirft sie erst beim Loslassen ab (`drop`), danach Rückkehr zur Hauptwaffe. |

---

## 6. 💬 Verbesserte Team-Calls auf den Pfeiltasten (ohne `ALT`)

> *(Mit gehaltenem `ALT` steuern die Pfeiltasten weiterhin die Crosshair-Auswahl `cm_edit`; sobald `ALT` losgelassen wird, sind automatisch wieder die Chat-Calls aktiv.)*

| Pfeiltaste | Alias | Ausgabe im Team-Chat (`say_team`) | Besonderheit |
|:-----------|:------|:----------------------------------|:-------------|
| **⬆️ Pfeil Hoch** | `+arrow_up` (`+ez`) | `♡` ➔ `♥` ➔ `❤` ➔ `❥` ➔ `♡` | **Abwechselnde Herzen** bei jedem Druck |
| **⬇️ Pfeil Runter** | `+arrow_down` (`nt`) | `🅽🅸🅲🅴 ♥ 🆃🆁🆈` ➔ `🄽🄸🄲🄴 ♡ 🅃🅁🅈` | **Kachelschrift** mit abwechselndem **Herz dazwischen** statt Leerzeichen |
| **➡️ Pfeil Rechts** | `+arrow_right` (`gj`) | `🅶🅾🅾🅳 ♥ 🅹🅾🅱` ➔ `🄶🄾🄾🄳 ♡ 🄹🄾🄱` | **Kachelschrift** mit abwechselndem **Herz dazwischen** statt Leerzeichen |
| **⬅️ Pfeil Links** | `+arrow_left` (`sry`) | **Drücken:** `ＳＯＲＲＹ!`<br>**Loslassen:** `♡` / `♥` / `❤` / `❥` | Große **Blockschrift** beim Drücken + beim **Loslassen automatisch ein Herz** |

---

## 7. 🔊 Audio-Standard & Geräte-Persistenz

- **Master-Lautstärke (`volume`):** Standard **`0.33`** (`r11_vol_normal`) · Leise-Modus **`0.22`** (`r11_vol_low`) · Boost (`+vol` / Duck / Sneak) **`0.66`** (`av_boost`, kehrt beim Loslassen immer sauber auf `0.33` zurück).
- **Equalizer-Profil (`snd_headphone_eq`):** **`1` (Crisp / Klar)** für präzise Schritte.
- **Audiogerät dauerhaft merken (`sound_device_override$1`):**
  - Alte `speaker_config 2`-Resets in `LEETED_13_5_02.cfg` sind deaktiviert (`speaker_config "-1"`).
  - Sobald du in CS2 ein Ausgabegerät wählst, speichert `LEETED_Engine.ps1` dessen Hardware-ID automatisch in `HKCU:\Software\LEETED\Netcode\SavedAudioDevice` und schützt sie vor jedem Reset.

---

## 8. 🌐 Netcode, CS2 Rate & TCP-Optimizer Profil (Standard-MTU = `1420 Bytes`)

### CS2 Netcode-Defaults
- **Standard-Bandbreite beim Start:** **`LOW` (`rate "98304"`)** + Windows AFD Socket-Buffer **`65536 Bytes` (64 KB Anti-Bloat)**
- **Netzwerk-Tick-Pufferung:** **`1 Tick` (`cl_net_buffer_ticks "1"`)**
- **Max Matchmaking Ping:** **`mm_dedicated_search_maxping "50"`**

### TCP-Optimizer `[netsh]` & Registry-Profil (wird bei jedem `🧹 NUR CLEAN`, `⚡ KALIBRIEREN` & `FIX` erzwungen)
- **`Standard-MTU`:** **`1420 Bytes`** (`netsh interface ipv4 set subinterface ... mtu=1420 store=persistent` auf allen aktiven Ethernet- & VPN-Adaptern)
- **`[netsh]` Global TCP:**
  - `AutoTuningLevelLocal = 3` (`normal`)
  - `ScalingHeuristics = 2` (`disabled`)
  - `CongestionProvider = 5` (`ctcp`)
  - `ReceiveSegmentCoalescing (RSC) = 2` (`disabled` / Reg `0`)
  - `ReceiveSideScaling (RSS) = 1` (`enabled`)
  - `EcnCapability = 1` (`enabled`)
  - `Chimney = 2` (`disabled`)
  - `Timestamps = 2` (`disabled`)
  - `MaxSynRetransmissions = 2` (Index `1`)
  - `NonSackRttResiliency = 2` (`disabled`)
  - `InitialRto = 3000 ms` · `MinRto = 300 ms`
- **Registry-Netzwerk-Parameter:**
  - `HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters`: `MaxUserPort = 65534`, `TcpTimedWaitDelay = 30`, `TcpNoDelay = 1`, `TcpAckFrequency = 1`, `TCPDelAckTicks = 0`, `DefaultTTL = <kalibriert, z.B. 57/58>`
  - `HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider`: `LocalPriority = 4`, `HostsPriority = 5`, `DnsPriority = 6`, `NetbtPriority = 7`
  - `HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched`: `NonBestEffortLimit = 0`
  - `HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\QoS`: `"Do not use NLA"` entfernt (`-1` / `SEL=0`)
  - `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile`: `NetworkThrottlingIndex = 0xffffffff` (`-1`), `SystemResponsiveness = 0`
  - `HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters`: `Size = 2`
  - `HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management`: `LargeSystemCache = 0`, `DisablePagingExecutive = 1`
  - `HKLM\SOFTWARE\Microsoft\MSMQ\Parameters`: `TCPNoDelay = 1`
  - `FEATURE_MAXCONNECTIONSPER1_0SERVER` & `FEATURE_MAXCONNECTIONSPERSERVER`: `explorer.exe = 11`, `iexplore.exe = 11`
  - `Tcpip\Parameters\Interfaces\{9D70786B-0139-4434-A410-7A6F917775ED}` & aktive Interfaces: `TcpAckFrequency = 1`, `TcpDelAckTicks = 0`, `TCPNoDelay = 1` (`{71D25F6A-914D-4B6B-852F-3039360B18F3}` bereinigt)

---

## 9. 🖱️ Mouse 1:1 Linear Hex, NVIDIA Sharpening & NT-Kernel (`eco1kd/cs2-hybrid-optimizer`)

- **CPLMouseFix 1:1 Linear Hex + 4-Sekunden Kernel-Watchdog:**
  - `MouseSpeed = "0"`, `MouseThreshold1 = "0"`, `MouseThreshold2 = "0"`, `MouseSensitivity = "10"` (6/11)
  - `SmoothMouseXCurve` = `00,00,00,00,00,00,00,00,00,a0,00,00,00,00,00,00,00,40,01,00,00,00,00,00,00,80,02,00,00,00,00,00,00,00,05,00,00,00,00,00`
  - `SmoothMouseYCurve` = `00,00,00,00,00,00,00,00,66,a6,02,00,00,00,00,00,cd,4c,05,00,00,00,00,00,a0,99,0a,00,00,00,00,00,38,33,15,00,00,00,00,00`
  - Win32 Kernel Live-Lock: `SystemParametersInfo(SPI_SETMOUSE = 0x0004, [0,0,0])` + `SPI_SETMOUSESPEED = 10` + `MouseDataQueueSize = 32`
- **NVIDIA Treiber-Locks (`nvlddmkm`):**
  - **Old Image Sharpening Filter frei:** `EnableGR535 = 0` in `HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS` und `...\nvlddmkm\Parameters\FTS`
  - **Low Latency & MSI Interrupts:** `EnableLowLatencyMode = 1`, `RmGpsPsEnablePerCpuCoreDpc = 1`, `MSISupported = 1`, `HwSchMode = 2` (HAGS AN)
- **Native NT-Kernel Optimierungen (`eco1kd/cs2-hybrid-optimizer`):**
  - **NT RAM Standby-List Purge:** `ntdll.dll!NtSetSystemInformation(80, 4)` mit `SeProfileSingleProcessPrivilege` & `SeIncreaseQuotaPrivilege`
  - **NT High-Precision ~0.5ms Timer Lock:** `ntdll.dll!NtQueryTimerResolution` + `NtSetTimerResolution(minRes, true)` + `GlobalTimerResolutionRequests = 1`
  - **Hardware-TSC & DynamicTick:** `tscsyncpolicy Enhanced`, `disabledynamictick yes`, `useplatformclock`/`useplatformtick` gelöscht
  - **Per-Exe Fullscreen Optimizations Disable:** `cs2.exe` = `"~ DISABLEDXMAXIMIZEDWINDOWEDMODE"` in `HKCU\...\AppCompatFlags\Layers` (ohne `RUNASADMIN` für 100 % Anti-VAC-Schutz)
  - **CS2 Priority & Defender-Ausschluss:** `Win32PrioritySeparation = 0x26` (38), `cs2.exe` CPU/IO Priority = `High` (`3`), Windows Defender Ausschluss für den CS2-Ordner.
