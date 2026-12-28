# Blaupause & Implementierungsplan — LEETED™ R14 PRO & DEVKiTZ™ Suite `v1.33.7.009[beta]`

> **Methodik:** `dkz-blueprint-plan-walkthrough` · **90/10-Regel (`§30`):** 90 % bestehende `R14-GOLD-2026-12-12` & `v1.33.7.008`-Architektur unverändert bewahren, 10 % gezielter Ausbau & Bugfix.  
> **Marken-Trennung:** **`LEETED™` (`LΞΞ7ΞÐ™`)** für alle CS2-/Ingame-/Gaming-/Publisher-Artefakte · **`DEVKiTZ™` (`DkZ™`)** für Windows-System-/Kernel-/Registry-/Skill-Artefakte.

---

## Goal Description

Dieses Release (`v1.33.7.009[beta]`) behebt den verifizierten **Source-2-Schleich-Schuss-Bug (`cl_allow_multi_input_binds`)**, setzt alle neuen **Crosshair-, Schatten-, Bomben-Smoke-Info-, Persistenz- (`host_writeconfig` + `EINFG` + `3x-Regel`) und UI-Anforderungen** um, reintegriert fehlende **R12-System-Tweaks**, ergänzt **2 neue Agenten-Skills** (CFG-Analyzer/Scorer & System-Pack-Merger) und erzeugt das vollständige, datenschutzbereinigte **Zielsystem-Master-Dokumentations- & Dual-PDF-Paket** unter `C:\Users\BAZE²\Documents\CS\Neuer Ordner (4)`.

---

## User Review Required

> [!IMPORTANT]
> **Verifizierte Ursache & Lösung des Schleich-Schuss-Bugs (`MOUSE1` nach Schleichfahrt tot):**  
> Die Analyse von CS2 (`client.dll` → `cl_allow_multi_input_binds`) und unseres Alias-Scanners hat exakt gezeigt, warum das Schießen während aktiver Schleichfahrt blockiert wurde:
> - Sobald die Schleichfahrt (`ALT+SHIFT` oder `SPACE+2xSHIFT`) aktiv war, zeigte `r14_shoot_sneak_hook` in `+cmf` auf `r14_sneak_latch_off` (`-sprint`). Dadurch sendete ein einziger Klick auf `MOUSE1` **gleichzeitig `+attack` UND `-sprint` im selben Input-Event**.
> - Seit Valves Multi-Input-Filter (`cl_allow_multi_input_binds 0` auf allen offiziellen Servern) verwirft Source 2 jeden Tastendruck, der mehr als eine Bewegungs-/Angriffs-Action (`+/-attack`, `+/-sprint`, `+/-jump`, `+/-duck`, `+/-forward` …) gleichzeitig auslöst — inklusive des restlichen Alias-Buffers, sodass `r14_shoot_sneak_hook` nicht einmal auf `noop` zurückgesetzt wurde.
> - **Fix (`AP-1`):** `+cmf` und `-cmf` senden **niemals** `-sprint` (100 % reines `+attack` / `-attack` → jeder Schuss löst sofort aus). Stattdessen entschärft `r14_shoot_sneak_hook` den Schleich-Latch-Zustand sofort und legt einen einmaligen `-sprint`-Reset auf die nächste Einzel-Taste ohne Action-Konflikt (`SPACE` im Wheel-Only-Modus, `Q`, `1..5` oder `SHIFT`); zusätzlich werden die beiden weiteren gefundenen Doppel-Actions auf `-qys` (`['-sprint', '-jump']`) und `-r14_ins_refresh` (`['-jump', '-sprint']`) bereinigt (`0` Multi-Action-Konflikte über alle 166 Tasten).

> [!NOTE]
> **3x-Regel & `host_writeconfig` ↔ `EINFG` Zusammenspiel (`AP-4`):**
> - Jede Ingame-Umschaltung (Crosshair, Sens, Viewmodel, Waffenhand, R14-Optionen) führt am Ende automatisch `host_writeconfig` aus (während des `<8ms` Boot-Durchlaufs stummgeschaltet, danach scharf).
> - Beim nächsten CS2-/PC-Neustart überschreibt `dkz-cs2-pro-restore.ps1` / `LEETED_Engine.ps1` diese vom Spiel gespeicherten Werte **nicht**, sondern behält sie aktiv und zählt pro geänderter Einstellung einen Streak-Zähler (`ADAPTIVE_3X_STATE.json`) hoch.
> - **`EINFG` (`INS`):** Lädt sofort `exec leeted/R14_DASHBOARD_LOCK.cfg` + `R14_REFRESH.cfg` + `host_writeconfig` → setzt alles sofort wieder 1:1 auf den Stand deines **LEETED Dashboards** zurück (und setzt den Streak auf `0`).
> - **Nach dem 3. Mal hintereinander unverändert gelassen (`streak >= 3`):** Der Wert wird automatisch als neuer **Dashboard-Standard** übernommen und direkt in Git committet.

---

## Teil A — Architektur-Übersicht (90/10-Prinzip)

```mermaid
flowchart TB
  subgraph CS2["LEETED™ R14 PRO CS2 Ingame-Engine (Depth <= 5 · 0 Multi-Action)"]
    M1["MOUSE1 (+cmf / -cmf)<br/>Reines +attack / -attack<br/>Sneak-Disarm ohne -sprint-Blockade"] --> PS["Nach ATTAX (Post-Shot)<br/>Kreis in Hellneon-Grün (#b6ff00 / 182,255,0)"]
    SP["SPACE (+qys · Sens 0.405)<br/>Roter Kreis (exakt wie bisher Post-Shot)"] --> SNKSP["Schleichen + SPACE<br/>gameinstructor_enable 1 + cl_autohelp 1<br/>+cl_show_team_equipment + +radarzoom"]
    KN["Messer (0.21 · Q+E & Q+SPACE)<br/>Riesiges T-Kreuz (len 255 · cl_crosshair_t 1)"] --> HWC["Auto host_writeconfig<br/>EINFG = Dashboard-Lock Reset"]
  end

  subgraph SUITE["DEVKiTZ™ x LEETED™ Suite UI & Adaptive Persistenz"]
    BARS["Fluid Top- & Bottom-Bars<br/>ResizeObserver: Scroll + ‹/› + SVG-Icons + Hover-Popover<br/>(unabhängig von Auflösung & 100%..175% DPI)"]
    CHB["5-Slot Start-Crosshair-Board<br/>Normal · ATTAX · Nach ATTAX · SPACE · Messer"]
    LPROF["Startparameter-Profilmanager (rechts unten)<br/>5 Presets + Eigene Profile + Versionierung"]
    BKPOP["Popup-Suite: Backups [1..9]<br/>+ Eigene MouseFixes + Eigene NetcodeFixes"]
    R12["Reintegrierte R12-Tweaks (Aktiv & Optional/Situativ)<br/>+ LEETED Preset: Schatten Hoch (2)"]
    ADAPT["3x-Regel Watcher + Auto-Git Commit"]
  end

  subgraph Zielsystem["Zielsystem Master-Übergabe: C:\Users\BAZE²\Documents\CS\Neuer Ordner (4)"]
    D1["01 Komplett-Config (1 MD + Dark/Hell PDF)"]
    D2["02 Windows-Fixes & System Komplett (1 MD + Dark/Hell PDF)"]
    D3["03 Publisher-Präsentation (16:9 HTML + Dark/Hell PDF)"]
    D4["04 Exklusives CS2 Ingame-Engine Handbuch (MD/HTML + Dark/Hell PDF)"]
    D5["05 Aktualisierte Handbücher + 06 Pläne/Tasks/Walkthroughs + 07 2 neue Skills"]
  end

  HWC --> ADAPT
  CHB --> CS2
  LPROF --> CS2
  CS2 --> Zielsystem
  SUITE --> Zielsystem
```

---

## Proposed Changes (`AP-1` bis `AP-9`)

### AP-1 — CS2 Ingame-Engine: Schleich-Schuss-Bugfix (`0` Multi-Action) & `Schleichen + SPACE` Bomben-Smoke-Info

#### [MODIFY] [02_move-jmp_b.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/core/02_move-jmp_b.cfg)
- **Zero-Multi-Action Fix für Schleichfahrt + Schießen:**
  - Neuer Alias `r14_sneak_disarm_on_shot`: Setzt bei `+cmf` (`r14_shoot_sneak_hook`) **kein `-sprint`** im Schuss-Frame ab, sondern stellt alle Schleich-Zeiger flach auf `Depth <= 5` zurück und schaltet einen einmaligen Einzel-Action-Reset `r14_snk_deferred_unsprint` (`-sprint; alias r14_snk_deferred_unsprint noop`) auf `SPACE` (Wheel-Only), `Q` (`+qyq`), `1..5` und `SHIFT` scharf.
  - `r14_jmp_wheel_up` im Standardmodus `Wheel-Only` (`opt_space_firstjump_0`) von `-jump` auf `noop` umstellen (verhindert `['-sprint', '-jump']` beim Loslassen von `SPACE`).
- **Neu: `Schleichen + SPACE` = Spiel-Info (Bombe in Smoke finden) + `+radarzoom` (`opt_sneak_space_info_1/_0`):**
  - Solange geschlichen wird (`SHIFT` gehalten **oder** Schleich-Toggle aktiv), schaltet `r14_sh_info_arm_on` den `SPACE`-Hook `r14_sp_sneak_info_dn` auf:
    ```cfg
    //#info (r14_sp_snk_info_on | Schleichen+SPACE: Spiel-Info/Bomben-Pfeil in Smoke + Team-Equip + Radarzoom AN)
    alias "r14_sp_snk_info_on"  "gameinstructor_enable true;cl_autohelp true;+cl_show_team_equipment;+radarzoom;alias r14_sp_sneak_info_up r14_sp_snk_info_off"
    //#info (r14_sp_snk_info_off | Schleichen+SPACE Loslassen: Spiel-Info + Radarzoom wieder sauber AUS)
    alias "r14_sp_snk_info_off" "gameinstructor_enable false;-cl_show_team_equipment;-radarzoom;alias r14_sp_sneak_info_up noop"
    ```
  - Wird `SHIFT` vor `SPACE` losgelassen, räumt `r14_sh_std_up` `r14_sp_sneak_info_up` ebenfalls sofort ab.

#### [MODIFY] [00_kern.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/core/00_kern.cfg) & [R14_REFRESH.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/R14_REFRESH.cfg)
- Entfernt gleichzeitiges `-jump;-sprint` aus dem `EINFG`-Release-Durchlauf (`0` Multi-Action-Treffer auf `ins` / `scancode73`).

---

### AP-2 — Neue 5-Zustands-Crosshairs (Post-Shot Hellneon-Grün, SPACE Roter Kreis, Messer T-Balken)

#### [MODIFY] [CROSS_MENU.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/CROSS_MENU.cfg), [01_sens_j.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/core/01_sens_j.cfg), [R14_SENS_RULES.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/R14_SENS_RULES.cfg) & [user_crosshairs.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_crosshairs.cfg)
1. **Nach ATTAX / Post-Shot (`r14_ps_ch_p1/p2`) → Hellneon-Grün Kreis (`182, 255, 0` / `#b6ff00`):**
   ```cfg
   alias r14_ps_ch_p1 "cl_crosshairstyle 1;cl_crosshair_recoil 0;cl_crosshairdot 0;cl_crosshair_t 0;cl_crosshair_gap 4;cl_crosshair_length 1;cl_crosshair_thickness 1;cl_crosshair_drawoutline 2"
   alias r14_ps_ch_p2 "cl_crosshaircolor 5;cl_crosshaircolor_r 182;cl_crosshaircolor_g 255;cl_crosshaircolor_b 0;cl_crosshaircolor_a 255;cl_crosshairoutline_r 0;cl_crosshairoutline_g 0;cl_crosshairoutline_b 0;cl_crosshairoutline_a 255;crosshair 1"
   ```
2. **SPACE (`0.405` Move, `r14_sp_ch_p1/p2`) → Exakt der rote Kreis, der bisher nach dem Schießen aktiv war (`CSH8ze...`):**
   ```cfg
   alias r14_sp_ch_p1 "cl_crosshairstyle 1;cl_crosshair_recoil 0;cl_crosshairdot 0;cl_crosshair_t 0;cl_crosshair_gap 4;cl_crosshair_length 1;cl_crosshair_thickness 1;cl_crosshair_drawoutline 2"
   alias r14_sp_ch_p2 "cl_crosshaircolor 5;cl_crosshaircolor_r 255;cl_crosshaircolor_g 0;cl_crosshaircolor_b 0;cl_crosshaircolor_a 255;cl_crosshairoutline_r 0;cl_crosshairoutline_g 0;cl_crosshairoutline_b 0;cl_crosshairoutline_a 255;crosshair 1"
   ```
3. **Messer (`0.21` Knife — bei `Q+E`, `Q+SPACE` & `slot3`) → Riesiges Kreuz als echter T-Balken (`cl_crosshair_t 1`, oberer Strich abgeschnitten):**
   ```cfg
   alias r14_kn_ch_p1 "cl_crosshairstyle 4;cl_crosshair_recoil 0;cl_crosshairdot 0;cl_crosshair_t 1;cl_crosshair_gap -4;cl_crosshair_length 255;cl_crosshair_thickness 1;cl_crosshair_drawoutline 2"
   alias r14_kn_ch_p2 "cl_crosshaircolor 5;cl_crosshaircolor_r 255;cl_crosshaircolor_g 0;cl_crosshaircolor_b 0;cl_crosshaircolor_a 200;cl_crosshairoutline_r 255;cl_crosshairoutline_g 255;cl_crosshairoutline_b 255;cl_crosshairoutline_a 180;crosshair 1"
   ```

#### [NEW] `cfg/user/user_start_crosshairs.cfg`
- Vom UI-Crosshair-Board geschriebene Override-Datei (UTF-8 ohne BOM, 100 % `//#info`), geladen am Ende von `user_crosshairs.cfg` für alle **5 Start-Slots** (`Normal`, `ATTAX`, `Nach ATTAX`, `SPACE`, `Messer`).

---

### AP-3 — `LEETED` Video-Preset Schatten auf `Hoch (2)` & R12-Tweaks Reintegration

#### [MODIFY] [LEETED_Engine.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Engine.ps1) & [dkz-cs2-pro-restore.ps1](file:///C:/DEVKiTZ/04_SYSTEM/startup/dkz-cs2-pro-restore.ps1)
1. **`LEETED` Video-Preset Schatten → `Hoch` (`"2"` statt `"3"` Sehr Hoch):** `setting.videocfg_shadow_quality` im `LEETED`-Zweig auf `"2"` stellen (`setting.videocfg_dynamic_shadows "1"` bleibt aktiv).
2. **Fehlende R12 / `v1.01.1_13` Windows-Tweaks wieder aufnehmen (Aktiv & Optional/Situativ):**
   - `mmcss_sfio_gamedvr` (**Standard AKTIV**): `SFIO Priority = "High"` (`MMCSS\Tasks\Games`) + `AppCaptureEnabled = 0` & `UseNexusForGameBarEnabled = 0`.
   - `dwm_mpo_overlay` (**OPTIONAL / SITUATIV**): `HKLM\SOFTWARE\Microsoft\Windows\Dwm\OverlayTestMode = 5` (Alt-Tab / Multi-Monitor Micro-Stutter Fix).
   - `nic_offload_lan` (**OPTIONAL / SITUATIV — Ethernet**): `Disable-NetAdapterRsc`, `Disable-NetAdapterLso`, `EnergyEfficientEthernet = Disabled`, `FlowControl = Disabled` (ignoriert WLAN/LTE automatisch).
   - `kernel_timer_irq8` (**OPTIONAL / SITUATIV**): `SerializeTimerExpiration = 0` & `IRQ8Priority = 1`.
   - `telemetry_cortana_off` (**OPTIONAL**): `AllowTelemetry = 0` & `AllowCortana = 0`.

---

### AP-4 — `host_writeconfig` Ingame-Persistenz + `EINFG` Dashboard-Reset + `3x-Regel` Auto-Default & Auto-Git

#### [MODIFY] [00_kern.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/core/00_kern.cfg), [07_hud_ins.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/core/07_hud_ins.cfg), [R14_SENS_RULES.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/R14_SENS_RULES.cfg), [leeterm-server.js](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/leeterm-server.js) & [LEETED_Engine.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Engine.ps1)
- Alle Ingame-Umschalter rufen `r14_hwc` (`host_writeconfig`, nach Boot scharf) auf; Neustarts behalten geänderte CS2-Werte.
- **`EINFG` (`-r14_ins_refresh`):** Lädt `exec leeted/R14_DASHBOARD_LOCK.cfg;exec leeted/R14_REFRESH.cfg;host_writeconfig` → setzt alles auf den LEETED-Dashboard-Stand zurück.
- **3x-Regel (`ADAPTIVE_3X_STATE.json`):** Bleibt ein im Spiel geänderter Wert über **3 aufeinanderfolgende Checks/Starts** unverändert (`streak >= 3`), übernimmt ihn die Suite automatisch als neuen Standard (`R14_DASHBOARD_LOCK.cfg` + `user_options.cfg` / `user_start_crosshairs.cfg` + `HKCU:\Software\LEETED`) und führt automatisch einen **Git-Commit** aus.

---

### AP-5 — Auflösungs- & Skalierungs-unabhängige Top- & Bottom-Leisten (`index.html` & `gamemode.html`)

#### [MODIFY] [index.html](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/index.html) & [gamemode.html](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/gamemode.html)
- **Dynamisch für jede Darstellung & Skalierung (nicht auf `1200×900` eingefroren):** `ResizeObserver` überwacht kontinuierlich `<header>` und `<footer id="tourFooter">`.
- Sobald die Volltext-Breite den verfügbaren Viewport übersteigt (egal ob `1200×900 @ 125%/150%`, `800×600`, Split-Screen oder `1080p @ 150%`), kollabieren lange Buttons automatisch zu klaren **SVG-Symbolen**, sitzen in einem horizontal verschiebbaren Scroll-Track mit **`‹` / `›` Schiebe-Pfeilen** (plus Mausrad-Horizontalscroll) und zeigen beim Maus-Hover sofort ein scharfes **`#dkzBarTooltip`-Popover** mit vollständigem Namen, exakter Funktion und aktivem Status. Auf breiten Monitoren entfalten sie sich automatisch wieder in die Volltext-Ansicht.

---

### AP-6 — UI: 5-Slot Start-Crosshair-Board, Startparameter-Profilmanager & Backup/MouseFix/NetcodeFix Popup-Suite

#### [MODIFY] [index.html](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/index.html), [leeterm-server.js](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/leeterm-server.js) & [LEETED_Backup.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Backup.ps1)
1. **5-Slot Start-Crosshair-Board:** Visuelles Board mit Live-Canvas-Vorschau, Preset-Auswahl, CS2-Sharecode-Import, `T-Balken`-Schalter und Farb-/Geometrie-Reglern für **`NORMAL`**, **`ATTAX`**, **`NACH ATTAX`**, **`SPACE`** und **`MESSER`**.
2. **Startparameter-Profilmanager (rechts unten in `#tourLaunchVideo`):** 5 mitgelieferte Start-Profile + Anlegen, Überschreiben, Versionieren (History-Rollback) und Löschen **eigener Startparameter-/Video-Profile** inkl. Auto-Git.
3. **Popup-Suite `#backupFixSuiteModal` (`⛨ BACKUP & FIX SUITE`):**
   - **Tab 1:** Alle `[1]`..`[9]` Funktionen deines `Game-Feeling Backup & Restore Tool` (`Registry`, `Netcode + netsh IST-Werte`, `Maus`, `Game-Feeling`, `ALLES`, `RESTORE_ALL.bat`, `Restore`, `CS2 CFG`).
   - **Tab 2:** **Eigene MouseFixes** (`[6]` — aktuelle Werte auslesen, benannte `Apply_<Name>.bat` + `.reg` erstellen & 1-Klick anwenden).
   - **Tab 3:** **Eigene NetcodeFixes** (aktuelle MTU/TTL/AFD/Throttling/AckFreq/NoDelay/CS2-Rate/Tick auslesen oder anpassen, benannte `NetcodeFix_<Name>\Apply_<Name>.bat` erstellen & 1-Klick anwenden).

---

### AP-7 — 2 Neue Agenten-Skills (`CFG Analyzer & Scorer` + `System-Adapted R14 Pack Merger`)

- **[NEW]** `C:\Users\BAZE²\.gemini\config\skills\leeted-cs2-cfg-analyzer-scorer\SKILL.md` + `scripts/analyze_and_score_cfg.py` (0–100 Pro-Score, Cbuf, BOM, `Depth <= 5`, `cl_allow_multi_input_binds`, Runtime-Binds, Orphan-`+`, Overrides).
- **[NEW]** `C:\Users\BAZE²\.gemini\config\skills\leeted-r14-system-pack-merger\SKILL.md` + `scripts/merge_r14_system_pack.py` (verschmilzt beliebige User-CFGs + Hardware-/Auflösungs-/Netzwerk-Profil in ein maßgeschneidertes R14-System-Pack).

---

### AP-8 — Komplettes Universelles Übergabe-Paket & Dual-PDFs in `C:\Users\BAZE²\Documents\CS\Neuer Ordner (4)`

1. `01_KOMPLETT_CONFIG_1DOKUMENT/` — Komplette R14-Config in **1 `.md`** + **1 Komplett-`.pdf`** (`+ _HELL.pdf`).
2. `02_WINDOWS_FIXES_UND_SYSTEM_KOMPLETT/` (`DEVKiTZ™`) — Alle Windows-Fixes, System-Konfigurationen, Backup-Tool & R12-Tweaks in **1 `.md`** + **1 Komplett-`.pdf`** (`+ _HELL.pdf`).
3. `03_PUBLISHER_PRAESENTATION/` (`LEETED™`) — 16:9 Publisher-Präsentation (`.html` mit animiertem Canvas + `.pdf` + `_HELL.pdf`).
4. `04_CS2_INGAME_ENGINE_HANDBUCH/` (`LEETED™`) — Handbuch **ausschließlich für die CS2 Ingame-Engine** (`.md` + `.html` + `.pdf` + `_HELL.pdf`).
5. `05_ALLE_HANDBUECHER_PDF_UND_HYPERFRAMES/` — Aktualisierte PDFs & HTMLs aller bestehenden Handbücher & Hyperframes (`v1.33.7.009`).
6. `06_BLAUPAUSEN_PLAENE_TASKS_WALKTHROUGHS/` — Volle Blaupausen, Implementierungspläne, Tasks & Walkthroughs (`.md` + `.pdf` + `_HELL.pdf`).
7. `07_UNIVERSAL_ENGINE_HANDOFF_UND_SKILLS/` — `00_START_HIER_WEITERGABE.md`, 1-Datei-Engine-Digest `.txt`, alle 11 Skills (inkl. der 2 neuen Skills), datenschutzbereinigte ZIPs & `SHA256_MANIFEST.json`.

---

### AP-9 — Sync, Auto-Git & Voll-Verifikation

- Voll-Sync über `Staging`, Live CS2 `cfg`, `04_SYSTEM\LEETED_Setup_v1.33.7.008`, `04_SYSTEM\startup`, `LEETED_R14_PRO_REPO`, `LEETERM_WEB_TM`, `Dokumente\ltdd` und `C:\Users\BAZE²\Documents\CS\Neuer Ordner (4)` + Git-Commits & GitHub-Update.

---

## Verification Plan

### Automated Tests
- `STRESS_TEST_R14_CFG.ps1` (Staging & Live) + `analyze_and_score_cfg.py`: `passed: true`, `bomFiles: 0`, `simFailures: 0`, `multiActionConflicts: 0`, Pro-Score `100/100`.
- Playwright E2E Viewport-Matrix (`800×600`, `960×720`, `1200×900`, `1280×960`, `1920×1080`): `0` abgeschnittene Leisten-Elemente, SVG-Collapse + `‹`/`›`-Scroll + Hover-Popover, 5-Slot Crosshair-Board, Startparameter-Profile & `#backupFixSuiteModal` fehlerfrei (`consoleErrors: []`).
- `3x-Regel` Integrations-Test (`streak 1 -> 2 -> 3` → Auto-Default + Git-Commit; `EINFG` → Dashboard-Reset).
- Chromium Dual-PDF DOM-Audit (`overflows: []`, `fonts: loaded`) & Privacy/Secret-Gate (`FORBIDDEN_HITS=[]`, `SECRET_HITS=[]`) auf `C:\Users\BAZE²\Documents\CS\Neuer Ordner (4)`.
