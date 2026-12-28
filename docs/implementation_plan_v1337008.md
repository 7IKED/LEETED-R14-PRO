# Implementierungsplan — LEETED™ R14 PRO & Suite `v1.33.7.008[beta]`

> **Basis:** `R14-GOLD-2026-12-12` + `v1.33.7.007[beta]` · **Leitprinzip (§30 — 90/10 Regel):** 90 % Planung & Best-Practice-Recherche, 10 % minimal-invasiver Umbau. Bewährtes bleibt 100 % erhalten; alle neuen CS2-Funktionen erhalten **Alt/Neu- sowie Einzel-/Subfunktions-Schalter** in `cfg/user/user_options.cfg` (**Startzustand = NEU aktiv**).

---

## 1. Ist-Abgleich: Was aus `v1.33.7.007[beta]` fertig ist vs. was in Phase 0 abgeschlossen wird

| Arbeitspaket (`v1.33.7.007[beta]`) | Status | Verifizierter Stand |
|:--|:--|:--|
| **AP-0** Master Extended Blaupause Hyperframe + Pro-Canvas | Fertig | `6/6` Slides, `0` Overflows, Dark + Hell PDFs gebaut |
| **AP-1** Skill `dkz-blueprint-plan-walkthrough` (DkZ vs. LEETED) | Fertig | Global + Skillpack angelegt |
| **AP-2** Core-Kürzung (`00_kern`..`09b_keymap`) + Depth `<= 5` Sneak & `Q+SPACE` | Fertig | `STRESS_TEST` (`87` Files, `166` Keys, `0` Fehler) & `verify_r14_depth5.py` (`0` Failures) |
| **AP-3** `gamemode.html` 12-Spalten Modul-Layout + Rate-Drossel + Reboot-Persistenz | Fertig | `verify_suite_ui.py` Exit `0` |
| **AP-4** LEETERM Duck Search (`/cfg` lokal + DuckDuckGo) | 98 % | Funktional live; Ticker-Text in `LEETERM_WEB_TM/index.html:826` (`DUCKDB-SUCHE` -> `DUCK SEARCH`) wird in Phase 0 bereinigt |
| **AP-5** 4-Ordner Notes-Mirror (`F2` / `ALT+F2`) + CS2 Sharecode-Decoder | Fertig | `user_notes_mirror.cfg` + `SYNC_NOTES_TO_CFG.py` aktiv |
| **AP-6** `LEETED_ESPORT_ORG_KIT` + Brand-Mappe (7 Ordner) | Fertig | `Dokumente\ltdd\09_ESPORT_ORG_AND_BRAND_KIT\` vorhanden |
| **Restpunkte AP-6 / Handoff** (`00_README_MASTER_INDEX.md`, `SHA256_MANIFEST.json`, `walkthrough.md`, Git-Commit) | **Offen -> Phase 0** | Werden direkt zu Beginn vollständig finalisiert |

---

## User Review Required

> [!IMPORTANT]
> **Vanilla-Regel & Offline-Integration von `12-Spalten Modul-Layout`, `daisyUI` und `TuiCss`:**
> Gemäß DEVKiTZ-Regelwerk (kein React/Vue/Angular, kein Tailwind-Build-Zwang) werden **12-Spalten Modul-Layout** (reines Vanilla ES6 + CSS), **daisyUI** (als lokales, vorgebautes Standalone-CSS `vendor/daisyui/daisyui-leeted.css`, gemappt auf `--accent: #fa1e4e`, `--bg: #060608` und Chamfer-Ecken) für `app/renderer/index.html` sowie **TuiCss** (`vendor/tuicss/tuicss-leeted.css` im klassischen BIOS/Terminal-Rahmen-Stil) für `LEETERM_WEB_TM` komplett **offline** eingebunden.

> [!WARNING]
> **Beide CS2-Crosshair-Sharecodes wurden vorab per Checksumme dekodiert (`cs2-v1-46C`):**
> Da Source-2-Aliase keinen Inventar- oder Sharecode-Importbefehl zur Laufzeit abfragen können, dekodieren wir deine beiden Codes deterministisch in echte `cl_crosshair*`-ConVars (`0.00 ms`, Tiefe `<= 5`):
> - **Nach Schuss (`-cmf`):** `CSH8zeBWBNJswKDHBkprsDzuiYrYLqixknA83HG2tS724T` -> `style 1, gap 4, length 1, thickness 1, dot 0, t 0, recoil 0, drawoutline 2, RGB 255/0/0/255, outline 0/0/0/255` (bleibt aktiv bis `SPACE`, `Q` oder `W`).
> - **SPACE Move-Crosshair (`0.405`):** `CSOBVAa3zJrthBE9S3RQCeRrQ7RjoOAoD55HMs9iJUsfLW` -> `style 2, gap -57, length 255, thickness 1, dot 0, t 0, recoil 1, drawoutline 2, RGB 255/0/0/64, outline 255/255/255/255`.

> [!CAUTION]
> **Backup & Restore Sicherheits-Gate (`accidental-data-loss-prevention`):**
> Fester Zielpfad wird `C:\Users\BAZE²\Documents\LEETED_BACKUPS\`. Während der automatischen Tests werden **ausschließlich Backups, MouseFix-Generierung und `RESTORE_ALL.bat`-Erzeugung** ausgeführt — **niemals** ein scharfer Registry-Restore (`Option 8`) oder Reboot (`shutdown /r`) ohne deine explizite Bestätigung.

---

## Open Questions

> [!IMPORTANT]
> Bitte kurz bestätigen (oder mit **"GO"** alle empfohlenen Defaults freigeben):
> 1. **Messer-Modus + `SPACE` Zusammenspiel:**
>    - Messer gezogen (ohne `SPACE`, z. B. via `Q+E`, `3`/`slot3` oder Kauf-Fallback) -> **Kombi-Alias `r14_knife_attax_021`** (`ATTAX-Crosshair` + Sens `0.21`).
>    - Sobald `SPACE` gehalten wird (egal ob mit Waffe oder Messer / `Q+SPACE`) -> **Move-Alias `r14_space_move_0405`** (Sens `0.405` + Crosshair `CSOBVA...`); beim Loslassen von `SPACE`: falls weiter Messer aktiv -> zurück auf `0.21 + ATTAX`, falls Waffe/Pistole -> `0.33` + gewähltes Crosshair. Passt das exakt so?
> 2. **4:3 vs. 16:9 bei `SPACE = 0.405`:** Soll `0.405` fest im aktiven 4:3-Profil gelten (und 16:9 optional auf `0.50` bleiben) oder in beiden Profilen `0.405` sein? *(Default: `0.405` als neuer Standardwert in `user_sens_high_new` für dein Startprofil).*
> 3. **Fester Backup-Ordner:** Ist `C:\Users\BAZE²\Documents\LEETED_BACKUPS\` (mit Zeitstempel-Unterordnern + `LATEST\` + deiner `GameFeeling_Backup_Restore.bat` direkt darin) genau der gewünschte Pfad im Dokumente-Ordner?

---

## Proposed Changes

```mermaid
flowchart TD
  P0["Phase 0: v1.33.7.007 Restpunkte + Clean Baseline"] --> W1["Neon Worker 1: CS2 R14 CFG Alt/Neu & Kettenbinds"]
  P0 --> W2["Hydro Worker 2: Game-Feeling Backup-Modul + Engine Net/Tick Sync"]
  P0 --> W3["Neon Worker 3: Suite UI (12-Spalten Modul-Layout + daisyUI + 42-Row Board + Popups)"]
  P0 --> W4["Hydro Worker 4: LEETERM_WEB_TM TuiCss Umbau"]
  W1 --> W5["Neon/Hydro Worker 5: 4 Skills + 4 Workflows + Integrations-Plan"]
  W2 --> W5
  W3 --> W6["Coordinator + Hydro Worker 6: Handbuch & Blaupause v1.33.7.008 PDFs/HTML"]
  W4 --> W6
  W5 --> QA["End-to-End QA Gates + ltdd SHA256 Sync + Git Commit"]
  W6 --> QA
```

### Swarm- & Subagent-Orchestrierung (inkl. Gemini Neon & Gemini Hydrogen)

Über das `swarm`-Board stehen **`gemini-4-neon-high` (Neon)** und **`gemini-4-hydrogen-high` (Hydro)** mit 100 % Kontingent bereit. Jede Datei hat genau **einen** Owner (keine Überschneidung):

| Worker | Modell | Verantwortungsbereich (strikte Datei-Isolation) |
|:--|:--|:--|
| `cfg-neon` | `gemini-4-neon-high` | `cfg/leeted/R14_SENS_RULES.cfg`, `core/01_sens_j.cfg`, `core/03_weap_qe.cfg`, `CROSS_MENU.cfg`, `user/user_options.cfg`, `verify_v008_cfg.py` |
| `backup-hydro` | `gemini-4-hydrogen-high` | `app/scripts/LEETED_Backup.ps1`, `Documents\LEETED_BACKUPS\GameFeeling_Backup_Restore.bat`, `LEETED_Engine.ps1` (Tick/Rate/Sysinfo-Erweiterung) |
| `suite-neon` | `gemini-4-neon-high` | `app/renderer/index.html`, `app/renderer/gamemode.html`, `dkz-feature-toggles.js`, `feature-map.json`, `Modulares 12-Spalten Layout-Gerüst`, `vendor/daisyui/*` |
| `leeterm-hydro` | `gemini-4-hydrogen-high` | `LEETERM_WEB_TM/index.html`, `LEETERM_WEB_TM/gamemode.html`, `LEETERM_WEB_TM/vendor/tuicss/*` |
| `skills-hydro` | `gemini-4-hydrogen-high` | 4 neue Skills + 4 `.agents/workflows/*.md` + `docs/PLUGIN_AND_GUIDE_INTEGRATION_BLUEPRINT.md` |
| `docs-neon` | `gemini-4-neon-high` | `LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.008.{html,pdf}` + `LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008.{html,pdf}` |
| `coordinator` | Coordinator | `leeterm-server.js` API-Merge, Mirror-Sync (`Staging` <-> `Live` <-> `Suite` <-> `ltdd`), alle QA-Gates & Git-Commit |

---

### Komponente 1 — CS2 R14 CFG Logik & modulare Alt/Neu-Schalter (`Depth <= 5`)

Alle Änderungen erfolgen zeigerbasiert (`0` Runtime-Binds, `100 % //#info`, `<= 300` Zeichen/Zeile, UTF-8 ohne BOM).

#### [MODIFY] [R14_SENS_RULES.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/R14_SENS_RULES.cfg) & [CROSS_MENU.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/CROSS_MENU.cfg)

1. **`+attax` Kettenbind (`+attack` -> `crosshair 0` -> … -> `crosshair 1` als letztes Glied):**
   - Token #1 in `+cmf` ruft `+qyf` (`+attack` als allererstes Token für exakten Source-2 Sub-Tick-Zeitstempel), danach `crosshair 0` (`cm_hide`), setzt die ATTAX-Parameter ohne vorzeitiges Einschalten (`cm_ashow_prep`) und schaltet erst als **letztes Kettenglied** `crosshair 1` (`cm_ashow_on`):
   ```cfg
   //#info (r14_attax_chain_dn | NEU: +attack zuerst -> crosshair 0 -> ATTAX -> letztes Glied crosshair 1)
   alias "r14_attax_chain_dn" "+qyf;crosshair 0;r14_sx_fire;hud_shoot_red;r14_shoot_sneak_hook;r14_g_shoot_close;cm_ashow_prep;crosshair 1"
   //#info (r14_attax_old_dn | ALT: bisherige direkte ATTAX-Umschaltung)
   alias "r14_attax_old_dn"   "r14_sx_fire;hud_shoot_red;r14_shoot_sneak_hook;r14_g_shoot_close;r11_fire_old_down"
   ```
2. **Post-Shot Crosshair `CSH8zeBWBNJswKDHBkprsDzuiYrYLqixknA83HG2tS724T` bis `SPACE`, `Q` oder `W`:**
   - Beim Loslassen von `MOUSE1` (`-cmf`) wird `-qyf;cl_crosshair_recoil 0;hud_base_white;r14_postshot_apply` ausgeführt.
   - `r14_postshot_apply` lädt die dekodierten ConVars von `CSH8ze...` und schaltet `r14_postshot_restore` scharf.
   - Sobald **`SPACE`** (`+qys`), **`Q`** (`+qyq`) oder **`W`** (`+r14_w_fwd`) gedrückt wird, stellt `r14_postshot_restore` sofort dein gewähltes Standard-Crosshair (`cm_idle` / `cross_saved` + `selected_color`) wieder her und setzt sich selbst auf `noop`.
3. **`SPACE`-only Move-Sens `0.405` + Move-Crosshair `CSOBVAa3zJrthBE9S3RQCeRrQ7RjoOAoD55HMs9iJUsfLW`:**
   - `SPACE` gedrückt (`+qys`) -> `sensitivity 0.405` (+ `r14_ch_space_move` = `CSOBVA...`, einzeln abschaltbar über Sub-Option `opt_sub_space_cross_1/0`) — **ausschließlich abhängig vom Halten/Loslassen der `SPACE`-Taste** (nicht von `Q`).
   - `SPACE` losgelassen (`-qys`) -> falls Messer-Zustand aktiv: zurück zu `r14_knife_attax_021`, sonst `0.33` + gewähltes Crosshair (sofern nicht sticky `0.205` aus aktivem Schuss).
4. **Messer-Kombi-Alias (`r14_knife_attax_021`):**
   - `alias "r14_knife_attax_021" "sensitivity 0.21;sensitivity_y_scale 1.5;cm_ashow"` — gebunden an alle Messer-Zustandsübergänge (`slot3` / `Q+E` Messer-Zweig / Kauf-Fallback) und automatisch zurückgesetzt beim Wechsel auf `slot1`/`slot2`/Rundenstart.

#### [MODIFY] [03_weap_qe.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/core/03_weap_qe.cfg) & [01_sens_j.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/core/01_sens_j.cfg)

5. **Neue `E`-Logik (Flash > Smoke beim Halten · Decoy > Hauptwaffe > Pistole beim Loslassen):**
   ```cfg
   //#info (r13_e_hold_nade_new | NEU: E halten zieht Flash [slot7], falls keine Flash da Smoke [slot8])
   alias "r13_e_hold_nade_new"   "<hand;slot3;slot8;slot7"
   //#info (r13_e_release_wpn_new | NEU: E loslassen zieht Decoy [slot9], sonst Hauptwaffe [slot1], sonst Pistole [slot2])
   alias "r13_e_release_wpn_new" "<hand;slot3;hand>;slot2;slot1;slot9"
   ```
   *(Die bisherige Kette `C4>Decoy>Flash>Messer` -> `Smoke` bleibt als `_old` über `opt_e_mode_0` jederzeit umschaltbar).*

#### [MODIFY] [user_options.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_options.cfg)

- Neuer strukturierter Schalterblock **D1..D8 (Alt/Neu + Subfunktionen)** — alle bei dir zum Start auf **`_1` (NEU)** gestellt:
  - `opt_preset_v008_new` / `opt_preset_v007_old` (Gesamt-Umschalter)
  - `opt_attax_chain_1` (`_0` = direkt)
  - `opt_postshot_cross_1` (`_0` = sofortiges `cm_idle`)
  - `opt_space_sens_0405_1` (`_0` = `0.41`) + Subfunktion `opt_sub_space_cross_1` (`CSOBVA...` bei SPACE an/aus)
  - `opt_knife_attax_021_1` (`_0` = Standard-Sens auf Messer) + Subfunktion `opt_sub_knife_cross_1` (ATTAX auf Messer an/aus)
  - `opt_e_flash_decoy_1` (`_0` = alte E-Kette) + Subfunktionen `opt_sub_e_hold_flash_1` & `opt_sub_e_rel_decoy_1`
  - **Startoptionen neu gesetzt:** `opt_extra_tick_1` (vorher `_0`, umschaltbar `_0` / `_1` / `_2`) und `opt_ragdolls_kills_1` (vorher `_0`, umschaltbar `_0` / `_1`).

---

### Komponente 2 — Startoptionen Tick/Ragdolls & paralleler Windows-Netcode-Sync

#### [MODIFY] [LEETED_Engine.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Engine.ps1) & [dkz-cs2-pro-restore.ps1](file:///C:/DEVKiTZ/04_SYSTEM/startup/dkz-cs2-pro-restore.ps1) (UTF-8 mit BOM)

- **Neuer Modus `tick_ragdoll_set` (+ Erweiterung `rate_live`):**
  - Schreibt `cl_net_buffer_ticks <0|1|2>` + `opt_extra_tick_<0|1|2>` sowie `cl_predict_kill_ragdolls <true|false>` + `opt_ragdolls_kills_<0|1>` synchron nach `user_options.cfg`, Live-CFG und `cs2_user_convars_0_slot0.vcfg`, und persistiert `Cs2ExtraTick=1` & `Cs2KillRagdolls=1` in `HKCU:\Software\LEETED`.
  - **Parallele Windows-Netsettings bei Tick-Wechsel:**
    - `Tick 0 (Direkt/LAN)`: `TcpAckFrequency=1`, `TcpNoDelay=1`, `TcpDelAckTicks=0`, `NetworkThrottlingIndex=0xFFFFFFFF`
    - `Tick 1 (Standard Match / Neu-Default)`: `TcpAckFrequency=1`, `TcpNoDelay=1`, `TcpDelAckTicks=0`, `NetworkThrottlingIndex=10` (geglätteter Micro-Jitter-Puffer)
    - `Tick 2 (Packet-Loss Schutz)`: `TcpAckFrequency=2`, `TcpDelAckTicks=1`, `NetworkThrottlingIndex=10`, `netsh int tcp set global autotuninglevel=normal`
  - **Parallele Windows-Netsettings bei Rate-Wechsel (`LOW`..`ULTRA`):**
    - Schaltet synchron `AFD\Parameters\DefaultReceiveWindow` & `DefaultSendWindow` (`65536` / `131072` / `262144` / `524288` Bytes) sowie `TcpWindowSize` passend zur CS2-Rate um und meldet beides live an UI & Overlay zurück.
- **Erweiterter `sysinfo`-Emit:** Liefert alle 42+ Hardware-, Kernel-, Netcode-, Input-, GPU- und CS2-Werte für das linke untere Board.

---

### Komponente 3 — Game-Feeling Backup & Restore Modul (`Dokumente\LEETED_BACKUPS`)

#### [NEW] [GameFeeling_Backup_Restore.bat](file:///C:/Users/BAZE%C2%B2/Documents/LEETED_BACKUPS/GameFeeling_Backup_Restore.bat) & [LEETED_Backup.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Backup.ps1)

- **Fester Pfad:** `C:\Users\BAZE²\Documents\LEETED_BACKUPS\`
  - Unterstruktur pro Snapshot: `Snapshots\<yyyyMMdd_HHmmss>\{Registry,Netcode,Mouse,GameFeeling,CS2_CFG,RESTORE}` + `LATEST\` Spiegel + `MouseFix_<Name>\Apply_<Name>.bat`.
- Deine übergebene `.bat` wird mit allen Menüpunkten **`[1]` bis `[8]`** 1:1 übernommen, auf den festen Dokumente-Pfad `%USERPROFILE%\Documents\LEETED_BACKUPS` verankert, gegen Leerzeichen in Pfaden gehärtet und um **`[9] CS2 CFG + LEETED Suite Profile mitsichern`** ergänzt (zusätzlich Kopie in `LEETED_R14_STAGING\startup\`).
- `LEETED_Backup.ps1` kapselt dieselben Operationen nicht-blockierend mit JSON-Ausgabe für Suite & Web-API (`backup_reg`, `backup_net`, `backup_mouse`, `backup_game`, `backup_all`, `create_mousefix`, `gen_restore_bat`, `list_backups`, `exec_restore` nur mit explizitem Confirm-Token).

#### [MODIFY] [leeterm-server.js](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/leeterm-server.js) & [main.js](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/main.js)
- Neue Endpunkte:
  - `GET /api/backups` (Snapshot-Liste, Größen, letzter Zeitstempel, vorhandene MouseFixes & `RESTORE_ALL.bat`)
  - `POST /api/backups` (Aktionen `net` / `mouse` / `game` / `reg` / `all` / `mousefix` / `gen_restore` / `open_dir`)
  - `GET /api/cfg-options` & `POST /api/cfg-options` (liest/schreibt alle Haupt- & Subfunktions-Schalter in `user_options.cfg` + Live-Mirror).

---

### Komponente 4 — Normale Suite (`Modulares 12-Spalten Layout`), 42-Zeilen-Board, Funktions-Popup, Profil-Guard & Responsive Overlay

#### [NEW] `app/renderer/vendor/12-Spalten Modul-Layout/` & `app/renderer/vendor/daisyui/daisyui-leeted.css`
#### [NEW] [dkz-feature-toggles.js](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/dkz-feature-toggles.js) & [feature-map.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/feature-map.json)
#### [MODIFY] [index.html](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/index.html) & [gamemode.html](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/gamemode.html)

1. **Normale Oberfläche (`index.html`) auf Modulares 12-Spalten Layout:**
   - Die Hauptbereiche (Linke Telemetrie-Spalte, Checks/Tools/Editor-Board, Startoptionen/Video/Netcode, neues Backup-Modul) liegen in einem 12-Spalten-`12-Spalten Modul-Layout`-Layout (verschiebbar, skalierbar, Layout-Reset-Button, persistent in `localStorage` & Setup-Profil) kombiniert mit offline `daisyUI`-Komponenten (`btn`, `badge`, `toggle`, `modal`, `collapse`, `join`) im `DkZ_LEETED`-Design.
2. **Board unten links (`#sys` / `renderSysTable`) wieder >3× ausführlicher (42+ Live-Werte) + Vollständigkeits-Restore:**
   - Gruppierte Voll-Auflistung aller PC-Hardware- & aktuellen Einstellungs-Werte (keinerlei Entfernung bestehender Elemente, inkl. der historischen Anzeigen aus `v1.33.7.08` wie Pin-Status, TTL-Kalibrierung, Deep-Clean-Status):
     - **PC HARDWARE (10):** CPU, Kerne/Threads (`-threads`), Base/Boost MHz, RAM Total/Frei, Standby-Cache, GPU, VRAM, GPU-Treiber, Mainboard, BIOS, OS/Build & Uptime.
     - **WINDOWS KERNEL & POWER (8):** Power-Plan, NT Timer Resolution (`0.5 ms`), `Win32PrioritySeparation`, MMCSS Games/GPU Priority, `SystemResponsiveness`, `DisablePagingExecutive`, GameDVR/FSO, Explorer/GameMode.
     - **NETCODE & WINDOWS AFD/TCP (9):** Aktiver NIC & Link-Speed, IPv4/Gateway, MTU Ethernet/VPN, Live-TTL, AFD Receive/Send Window (`Bytes`), `TcpNoDelay`/`TcpAckFrequency`, `NetworkThrottlingIndex`, QoS `NonBestEffortLimit`, DNS.
     - **INPUT, MOUSE & DISPLAY (6):** CPL 1:1 MouseFix (`Speed/Thresh 0/0/0`), `SmoothMouseCurve` Linear-Status, HID/Mouclass Queue, Aktive Auflösung & Display-Mode, NVIDIA `EnableGR535`/`LowLatency`, Reflex-Stufe.
     - **CS2 R14 ENGINE & BACKUP (10):** Aktives Setup-Profil, CS2 Rate, **CS2 Extra Tick (`0/1/2`)**, **Kill-Ragdolls (`AN/AUS`)**, Spielerkontrast, Sens-Triplet (`Schuss / Basis / SPACE 0.405`), Messer-Modus (`0.21 + ATTAX`), ATTAX-Kettenbind & Post-Shot (`CSH8...`), E-Kette (`Flash>Smoke / Decoy`), Boot-Persistenz & Letztes Backup.
3. **CS2 Funktions- & Subfunktions-Popup (`#csFeatureModal`):**
   - Öffnet per Button **`CS2 FUNKTIONEN (ALT/NEU)`** in `index.html` und `gamemode.html`.
   - Baumansicht mit Eltern-Schalter (An / Alt / Neu) **und** einzeln zu-/abschaltbaren Subfunktionen (z. B. unter *SPACE-System*: Sens `0.405` an/aus, Move-Crosshair `CSOBVA...` an/aus, Bhop-Wheel an/aus; unter *Schießen*: ATTAX-Kettenbind an/aus, Post-Shot `CSH8...` an/aus, Sticky `0.205` an/aus; unter *Taste E*: Hold Flash>Smoke, Release Decoy>Waffe; unter *Messer*: `0.21` Sens, ATTAX Crosshair).
4. **Profil-Erstellung im Tier-/ULTIMATE-Bereich & Smart Profile Diff-Guard:**
   - Direkt neben der `ULTIMATE / PRO / HIGH`-Profilanzeige sitzt **`+ PROFIL ANLEGEN`**.
   - **Kein blindes Überschreiben mehr:** Sobald aktuelle Einstellungen vom gewählten Profil abweichen oder ein Preset/Regler bestehende Werte überschreiben würde, erscheint das **Profil-Entscheidungs-Modal** (*„Aktuelle Einstellungen als neues Profil speichern“* · *„Vorhandenes Profil auswählen & aktivieren“* · *„Nur direkt anwenden“* · *„Abbrechen“*).
5. **Responsive Modulares Pro-Gaming Overlay (`gamemode.html`) für alle Auflösungen:**
   - Top-Leiste und Widget-Header nutzen mehrzeiliges Flex-Wrap + kompakte Breakpoints (`<= 1366px`, `<= 1280px` für CS2 `1280×960` 4:3, `<= 1024px`), sodass **jeder Button und jede Funktion** ohne horizontales Abschneiden sichtbar und klickbar bleibt.

---

### Komponente 5 — `LEETERM_WEB_TM` mit TuiCss (statt 12-Spalten Modul-Layout)

#### [NEW] `LEETERM_WEB_TM/vendor/tuicss/tuicss-leeted.css`
#### [MODIFY] [LEETERM_WEB_TM/index.html](file:///C:/DEVKiTZ/01_PROJECTS/LEETERM_WEB_TM/index.html) & [LEETERM_WEB_TM/gamemode.html](file:///C:/DEVKiTZ/01_PROJECTS/LEETERM_WEB_TM/gamemode.html)

- Umbau der Web-Terminal-Oberfläche auf **TuiCss** (echte Text-User-Interface-Fenster `.tui-window`, Doppelrahmen-Boxen `.tui-fieldset`, Top-Menüleiste `.tui-nav`, Statuszeile `.tui-statusbar`, Tastatur-Shortcuts `[F1..F10]` / `[ESC]`) in den 3 LEETED-Themes (`Dunkel`, `Hell`, `Matrix`) — bewusst **ohne 12-Spalten Modul-Layout**.
- Duck Search (`#duckHoverBar` + ESC-Drawer), `/cfg`-Filter, Live-Telemetrie, Backup-Trigger und Funktions-Toggles bleiben voll integriert; veralteter Ticker-Text `DUCKDB-SUCHE` wird auf `DUCK SEARCH` aktualisiert.

---

### Komponente 6 — Neue Skills, Workflows & Integrations-Implementierungsplan für spätere Guides/Tools

1. **4 neue Skills (`C:\Users\BAZE²\.gemini\config\skills\` + Spiegel in `LEETED_R14_SKILLPACK_EXPORT` & `ltdd\06_...\skills`):**
   - `leeted-game-feeling-backup` (**LEETED™**): Fester Backup-Tresor `Dokumente\LEETED_BACKUPS`, Registry/Mouse/Netcode/MMCSS/CS2-Sicherung, MouseFix-Synthese & sichere Restore-Gates.
   - `leeted-cs2-feature-toggles` (**LEETED™**): Modulare Alt/Neu- & Subfunktions-Zeigerarchitektur (`opt_*` / `opt_sub_*`), `feature-map.json`, Depth `<= 5` Kettenbind-Regeln & CS2-Sharecode-ConVar-Synthese.
   - `leeted-guide-tool-integration` (**LEETED™**): Verbindlicher Integrations-Standard für künftige 3D-Map-Guides, Trainings-Tools, Overlays und externe Skripte.
   - `dkz-leeted-release-pipeline` (**DEVKiTZ™**): End-to-End Release-, Hyperframe-, `ltdd`-SHA256-Manifest- und Multi-Agent-Verifikations-Pipeline.
2. **4 ausführbare Workflows (`C:\DEVKiTZ\.agents\workflows\*.md` + Python `run_workflow`-Skript):**
   - `leeted-backup-restore.md`, `leeted-feature-toggle-sync.md`, `leeted-guide-onboarding.md`, `dkz-leeted-release.md`.
3. **Integrations-Blaupause für spätere Guides & Tools:**
   - **[NEW]** `LEETED_R14_STAGING/docs/PLUGIN_AND_GUIDE_INTEGRATION_BLUEPRINT.md` + `app/renderer/leeted-integration-manifest.json`: Dokumentiert exakt, wie sich zukünftige Guides (z. B. Refrag/CSAFAP-Packs), Hardware-Tools oder Binds über `user/user_options.cfg`, `feature-map.json`, `notes/00_INBOX/*.md` und `/api/cfg-options` einklinken, ohne jemals `core/*.cfg` zu überschreiben.

---

### Komponente 7 — Neue Ausgaben von Handbuch & Master-Blaupause (Alt-Dateien bleiben erhalten!)

Alle bestehenden HTML- und PDF-Dateien (`LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH.pdf` & `LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME.{html,pdf}`) bleiben **unangetastet** als Referenz bestehen:

1. **[NEW] `LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.008.{html,pdf}` (+ `_HELL.pdf`):**
   - Kopiert das bestehende Handbuch 1:1 als Vorlage und bessert gezielt alle Neuerungen aus (`+attax` Kettenbind, Post-Shot `CSH8...` bis `SPACE/Q/W`, `SPACE`-only `0.405` + `CSOBVA...`, Messer `0.21 + ATTAX`, neue `E`-Kette `Flash>Smoke / Decoy>Waffe`, `Tick=1` & `Ragdolls=1`, Alt/Neu-Optionen, gekürzte `core/`-Namen, `F2` Notes & Backup-Modul).
   - Gespeichert in `LEETED_R14_STAGING\docs\`, `Documents\LEETED_R14_HYPERFRAME_EXPORT\` und `Documents\ltdd\05_HYPERFRAMES_GRAPH_AND_DOCS\docs\`.
2. **[NEW] `LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008.{html,pdf}` (+ `_HELL.pdf`):**
   - Kopiert die Master-Extended-Blaupause als Vorlage, ergänzt die neuen `v1.33.7.008`-Arbeitspakete (Backup-Tresor, Alt/Neu-Popup, Tick/Netcode-Parallel-Sync, Modulares 12-Spalten Layout vs. TuiCss, Guide-Integrationsplan) und wird live unter `http://127.0.0.1:1338/LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008.html#frame-01` bereitgestellt.

---

## Verification Plan

### Automated Tests
```powershell
# 1. CS2 Source-2 Depth <= 5 Simulator (inkl. ATTAX-Kette, Post-Shot Reset auf SPACE/Q/W, SPACE 0.405, Messer 0.21, E-Kette & Alt/Neu-Schalter)
python scratch\verify_r14_depth5.py "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg" "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
python scratch\verify_v008_features.py

# 2. Stress-Test & Audit (0 BOM, 0 Runtime-Binds, 0 Missing //#info, <=300 Chars, 0 Overrides)
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\STRESS_TEST_R14_CFG.ps1" -CfgRoot "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg"
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\STRESS_TEST_R14_CFG.ps1" -CfgRoot "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg"
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\AUDIT_R14_CFG.ps1" -CfgRoot "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg"

# 3. Backup-Modul Trocken- & Live-Backup-Test (Netcode + Mouse + GameFeeling + CS2 + MouseFix + Restore-BAT Generierung nach Documents\LEETED_BACKUPS — OHNE Restore!)
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\app\scripts\LEETED_Backup.ps1" -Mode backup_non_hive

# 4. PowerShell 5.1 AST + UTF-8 BOM Gate & Node Syntax Gate
# (Alle .ps1 mit UTF-8 BOM + 0 Parse-Errors; alle .js mit node -c Exit 0)

# 5. Playwright Headless UI & Responsive E2E Gate (Suite Modulares 12-Spalten Layout, 42+ Board-Zeilen, Funktions-Popup, Profil-Diff-Modal, Overlay 1024..2560px inkl. 1280x960, LEETERM TuiCss)
python scratch\verify_suite_and_tui_v008.py

# 6. Hyperframe & Handbuch v1.33.7.008 Chromium Print/DOM Audit + Dokumente\ltdd SHA-256 Integrität (0 missing, 0 mismatch)
```

### Manual Verification
1. **Im Spiel (`EINFG` Refresh / Neustart):**
   - Schuss (`MOUSE1`): `+attack` löst sofort aus, ATTAX schaltet am Kettenende `crosshair 1`; beim Loslassen erscheint `CSH8ze...` und springt erst bei `SPACE`, `Q` oder `W` auf dein gewähltes Crosshair zurück.
   - `SPACE` allein: Sens `0.405` + `CSOBVA...`; Loslassen -> `0.33`.
   - Messer: Sens `0.21` + ATTAX; `E` im Stand: Flash (sonst Smoke), Loslassen: Decoy (sonst Hauptwaffe, sonst Pistole).
2. **In der Suite & `LEETERM_WEB_TM`:**
   - Unten links im Board alle 42+ Hardware- & aktiven Einstellungswerte prüfen, im Funktions-Popup einzelne Funktionen/Subfunktionen zwischen **NEU / ALT / AUS** umschalten, Profil-Nachfrage beim Ändern testen und in `Dokumente\LEETED_BACKUPS` den erzeugten Snapshot prüfen.
