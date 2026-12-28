# LΞΞ7ΞÐ™ R14 PRO — BINDS & KOMBOS (`v1.33.7.009[beta]`)

> **EINE DEVKiTZ™ ENTWICKLUNG · ENGINE BASELINE `R14-GOLD-2026-12-12`**  
> **Zero-Multi-Action Sneak+Shoot Fix (`cl_allow_multi_input_binds 0`), 5-State Crosshairs (Post-Shot Hellneon-Grün `#b6ff00`, `SPACE 0.405` Roter Kreis, Messer T-Balken), `Schleichen+SPACE` Bomb-in-Smoke-Info + Radarzoom, `host_writeconfig` + `EINFG` Dashboard-Lock + `3×-Regel`, Fluid Bars, Backup/MouseFix/NetcodeFix Suite & 11 Skills (100/100 Pro-Score).**

![Release](https://img.shields.io/badge/Release-v1.33.7.009%5Bbeta%5D-fa1e4e?style=flat-square)
![Engine](https://img.shields.io/badge/Engine-R14--GOLD--2026--12--12-111116?style=flat-square)
![Source 2 Depth](https://img.shields.io/badge/Source%202%20Depth-%E2%89%A4%205-00b86b?style=flat-square)
![SDL Latency](https://img.shields.io/badge/SDL%20Input-0.00ms%20Static-00b86b?style=flat-square)
![Stress Test](https://img.shields.io/badge/Stress--Test-89%2F89%20PASS%20(100%2F100)-00b86b?style=flat-square)
![Tick / Ragdolls](https://img.shields.io/badge/Tick%20%7C%20Ragdolls-1%20%7C%201%20STD-3b82f6?style=flat-square)

---

## Downloads, PDF-Handbücher & Verwandte Repositories

| Ressource | Beschreibung | Direktlink |
|:----------|:-------------|:-----------|
| **GitHub Release `v1.33.7.009-beta`** | Komplettpaket inkl. Sneak+Shoot Fix, 5-Slot Crosshair Board & Fluid Bars | [Releases · `v1.33.7.009-beta`](https://github.com/7IKED/LEETED-R14-PRO/releases/tag/v1.33.7.009-beta) |
| **Binds & Kombos Handbuch (`v009` Dunkel/Hell PDF)** | Aktuelle Tastenbelegungen, 5 Crosshairs, Sneak+Shoot Fix & Backup-Suite | [Dunkel PDF](docs/LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.009.pdf) · [Hell PDF](docs/LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.009_HELL.pdf) · [HTML](docs/LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.009.html) |
| **Master Extended Blaupause (`v009` Dunkel/Hell PDF)** | Architektur-Präsentation inkl. `3×-Regel` & Dashboard-Lock | [Dunkel PDF](docs/LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.009.pdf) · [Hell PDF](docs/LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.009_HELL.pdf) · [HTML](docs/LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.009.html) |
| **Binds & Kombos Handbuch (`v008` Referenz)** | Vorherige 9-Seiten-Ausgabe (Archiv) | [`LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.008.pdf`](docs/LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.008.pdf) |
| **Master Extended Blaupause (Dunkel / Hell PDF · 8× 16:9)** | Vollständige Architektur-Präsentation inkl. HTML | [Dunkel PDF](docs/LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008.pdf) · [Hell PDF](docs/LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008_HELL.pdf) · [HTML](docs/LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008.html) |
| **Guide- & Tool-Integrations-Blaupause** | 5 Plugin-Slots für 3D-Map-Guides, Audio & HUD-Tools | [`PLUGIN_AND_GUIDE_INTEGRATION_BLUEPRINT.md`](docs/PLUGIN_AND_GUIDE_INTEGRATION_BLUEPRINT.md) |
| **Engine Baseline (`R14-GOLD-2026-12-12`)** | Verifizierte 10 Engine-Garantien & Referenz-Matrix | [`ENGINE_BASELINE_2026-12-12.md`](ENGINE_BASELINE_2026-12-12.md) |
| **`LEETERM[WEB]™*` (`TuiCss` Terminal-UI :1337)** | Web-Terminal, Duck Search, 44-Zeilen-Telemetrie & Drawer | [`7IKED/LEETERM-WEB-TM`](https://github.com/7IKED/LEETERM-WEB-TM) |
| **LEETED™ Brand Suite** | GSI, Demo-Parser & Telemetry-Collection | [`7IKED/LEETED-BRAND-SUITE`](https://github.com/7IKED/LEETED-BRAND-SUITE) |

---

## Inhaltsverzeichnis

- [Kapitel 0 — R14 PRO Lade-Kette & Modul-Architektur (`< 36 KB` Anti-Cbuf-Overflow)](#kapitel-0--r14-pro-lade-kette--modul-architektur--36-kb-anti-cbuf-overflow)
- [Kapitel 1 — Maus, Zero-SDL Mausrad-Router & Vollständige Tasten-Matrix](#kapitel-1--maus-zero-sdl-mausrad-router--vollständige-tasten-matrix)
- [Kapitel 2 — `SPACE` / `Q` / `E` Herzstück, Messer-Alias `0.21`, `B+SPACE` Swap & `N`](#kapitel-2--space--q--e-herzstück-messer-alias-021-bspace-swap--n)
- [Kapitel 3 — Taste `E` (`+use_buy`) Kontext-Engine & Nach-Kauf Auto-Equip](#kapitel-3--taste-e-use_buy-kontext-engine--nach-kauf-auto-equip)
- [Kapitel 4 — Sensitivity-Kurve (`Y-Scale 1.50`), Taste `J` (2. Ebene) & Audio/Voice-Kurve](#kapitel-4--sensitivity-kurve-y-scale-150-taste-j-2-ebene--audiovoice-kurve)
- [Kapitel 5 — Schleich-Toggle (`SHIFT`) State-Machine](#kapitel-5--schleich-toggle-shift-state-machine)
- [Kapitel 6 — Chat, Taktik- & Hype-Calls, `F2` Notes-Mirror & `F3..F12` IGL-Taktiken](#kapitel-6--chat-taktik---hype-calls-f2-notes-mirror--f3f12-igl-taktiken)
- [Kapitel 7 — Crosshairs (`user_crosshairs.cfg`) & Modulare Alt/Neu-Schalter (`user_options.cfg`)](#kapitel-7--crosshairs-user_crosshairscfg--modulare-altneu-schalter-user_optionscfg)
- [Kapitel 8 — Granaten, Viewmodel, Hand, Donate, Desktop Suite, Backup-Tresor & Schnellstart](#kapitel-8--granaten-viewmodel-hand-donate-desktop-suite-backup-tresor--schnellstart)

---

## Kapitel 0 — R14 PRO Lade-Kette & Modul-Architektur (`< 36 KB` Anti-Cbuf-Overflow)

Alle **88 `.cfg`/`.rc`-Dateien** (`87` geprüfte Script-Module im Stress-Test) sind **UTF-8 ohne BOM** (`0` `Unknown command ''!`), strikt **unter 36 KB je Datei** (Schutz gegen den Source-2 `64 KB` Cbuf-Overflow), zu **100 % mit `//#info (...)` dokumentiert** und auf **`Depth <= 5`** verifiziert (`0` Sim-Fehler, `166` Tasten-Sweep).

```mermaid
flowchart LR
  A["cfg/valve.rc<br/>fps_max 999"] --> B["cfg/leeted/R14.cfg<br/>Master Loader"]
  B --> C["R14_STATE_1/2.cfg<br/>Sens / Calls / Donate"]
  C --> D["core/00_kern..09b_keymap<br/>11 Core-Kurznamen"]
  D --> E["cfg/user/*.cfg<br/>Opts / Crosshairs / F2"]
  E --> F["R14_SENS_RULES.cfg<br/>Depth <= 5 Gold Lock"]
```

### Die 11 Core-Module (`cfg/leeted/core/`)

| Modul | Größe | Aufgabe |
|:------|:------|:--------|
| [`00_kern.cfg`](cfg/leeted/core/00_kern.cfg) | 9,59 KB | Zero-SDL Kernel, statische Input-Hooks & Sicherheits-Locks |
| [`01_sens_j.cfg`](cfg/leeted/core/01_sens_j.cfg) | 34,92 KB | Dynamische Sens-Engine (`0.205 / 0.21 / 0.33 / 0.405`), Y-Scale `1.50`, `J` 2. Ebene, ATTAX-Kette & Post-Shot `CSH8` |
| [`02_move-jmp_b.cfg`](cfg/leeted/core/02_move-jmp_b.cfg) | 25,26 KB | Movement, `SPACE`, `B+SPACE` Live-Swap, `N` Duckjump↔Silent, `ALT+B`, `SPACE+2xSHIFT` Sneak-Latch |
| [`03_weap_qe.cfg`](cfg/leeted/core/03_weap_qe.cfg) | 27,69 KB | `Q` / `Q+SPACE` / `Q+E` / `Q+MWUp`, `r14_knife_attax_021`, `E` Kontext-Engine (`opt_e_flash_decoy_1/_0`) |
| [`04_nade_34.cfg`](cfg/leeted/core/04_nade_34.cfg) | 4,31 KB | Granaten-Rad `3` (Non-Damage) & `4` (Damage) mit Wheel-Routing |
| [`05_drop-g.cfg`](cfg/leeted/core/05_drop-g.cfg) | 9,97 KB | `CAPSLOCK` C4-/Nade-/Weapon-Drop Fallback, `G` Graffiti-Menü & `SPACE+G` Fast-Graffiti |
| [`06_rad_vox.cfg`](cfg/leeted/core/06_rad_vox.cfg) | 4,60 KB | `R` Silent-Reload + Radarzoom, `TAB` Voice-Ducking `0.11`, `M` Team-Mute, `ALT+V` Clutch-Fix |
| [`07_hud_ins.cfg`](cfg/leeted/core/07_hud_ins.cfg) | 2,33 KB | HUD-Farbsteuerung, `POS1` (`-faceit`), `EINFG` Keymap & `<8ms` `R14_REFRESH.cfg` |
| [`08_buy_eco.cfg`](cfg/leeted/core/08_buy_eco.cfg) | 2,58 KB | `ALT` Donate-Buymenu, Numpad Auto-Drop, `ALT+Y/X/C/F` Direktkauf & `rdygo` Auto-Equip |
| [`09_boot-man.cfg`](cfg/leeted/core/09_boot-man.cfg) | 4,70 KB | Boot-Sequenz, Konsolen-Status, `I` / `ALT+I` Live-Info & Anleitung |
| [`09b_keymap.cfg`](cfg/leeted/core/09b_keymap.cfg) | 3,57 KB | 1:1 Scancode-Sync & vollständige ASCII-Tastaturkarte |

---

## Kapitel 1 — Maus, Zero-SDL Mausrad-Router & Vollständige Tasten-Matrix

### 1.1 Maus & Zero-SDL Mausrad-Diagramm (5 Kanäle)

| Kanal | Alias / Bind | Exakte Wirkung |
|:------|:-------------|:---------------|
| **`MOUSE1`** | `+cmf` / `-cmf` | **ATTAX Chain (`opt_attax_chain_1`):** `#1 +attack` → `crosshair 0` → ATTAX-Prep → `crosshair 1` als letzter Befehl + Sens `0.205` sticky (`4:3`) + HUD Rot + Sneak-Reset. **Release (`-cmf`):** Post-Shot `CSH8ze...` (`opt_postshot_cross_1`) aktiv bis `SPACE`, `Q` oder `W` |
| **`MOUSE2`** | `+attack2` | Direktes Zoom / Scope / Burst / Schalldämpfer ohne Delay, `zoom_sensitivity_ratio` kalibriert |
| **`MOUSE3`** | `+ctrl_duck` | Ducken + Schritt-Audio-Boost `0.66` (`STRG` bleibt natives `+duck` für die Spectator-Map im Tod!) |
| **`MWheelUp`** | `+r14_mwup` | **5 Kontext-Modi:** (1) Normal = Reload (Waffe bleibt) · (2) `Q + MWUp` = Pistole fest einrasten · (3) `SPACE+W+MWUp` = Messer · (4) `CAPS+MWUp` = einzelne Granate droppen · (5) `3/4 + MWUp` = Granaten rückwärts drehen |
| **`MWheelDown`** | `+r14_mwdown` | **3 Fälle:** (A) `SPACE` gedrückt = Bunnyhop-Wheel (`+jump/-jump`) · (B) `3` oder `4` gehalten = Granaten-Rad vorwärts · (C) sonst = **KOMPLETT AUS (`noop`)** — kein versehentlicher Sprung im Gefecht |

> **Warum Zero-SDL Mausrad-Routing?** Klassische Configs nutzen `bind mwheeldown +jump` zur Laufzeit — in Source 2 verursacht jeder dynamische `bind`-Befehl Mikroruckler im `InputService`. **LΞΞ7ΞÐ™ R14 PRO** bindet `mwheelup` und `mwheeldown` exakt einmal statisch auf `+r14_mwup` und `+r14_mwdown`. Nur der interne Alias-Zeiger wechselt verzögerungsfrei (`0.00ms` Latenz).

### 1.2 Vollständige Tasten- & Kombinations-Matrix (1:1 Scancode Sync)

| Taste / Kombo | Alias / Technik | Exakte Wirkung im Spiel |
|:--------------|:----------------|:------------------------|
| **`MOUSE1`** | `+cmf` / `-cmf` | **ATTAX Chain (`opt_attax_chain_1`):** `+attack` (`#1`) → `crosshair 0` → ATTAX Setup → `crosshair 1` zuletzt + Sens `0.205` sticky. **Release (`opt_postshot_cross_1`):** Post-Shot `CSH8ze...` aktiv bis `SPACE`, `Q` oder `W` → Auto-Restore (`cm_idle`). |
| **`SPACE`** | `+qys` / `opt_space_sens_0405_1` | Sens **`0.405`** strikt abhängig nur von `SPACE` (Hold = `0.405` + Crosshair `CSOBVA...` via `opt_sub_space_cross_1`, Release = `0.33`); Bhop-Wheel nur bei `SPACE`; **KEIN** Waffenwechsel. |
| **`Q` / `Q+SP` / `Q+E`** | `+qyq` / `r14_knife_attax_021` | **`Q+SPACE` (`Depth <= 5`):** Messer (`slot3`) → `SPACE` los = Pistole (`slot2`) → `Q` los = Hauptwaffe (`slot1`). **`Q+E` Messer** aktiviert Kombi-Alias **ATTAX + Sens `0.21`** (`opt_knife_attax_021_1`). **`Q+MWUp`** = Pistol-Lock. |
| **`E`** | `+use_buy` / `opt_e_flash_decoy_1` | `cl_use_opens_buy_menu 0` & `-use` (`#1`). Mit **`W`/`SHIFT`/Sneak**: nur Tür/Aufheben. **Stand NEU:** Hold = **Flash (`7`) > Smoke (`8`)**; Release = **Decoy (`9`) > Hauptwaffe (`1`) > Pistole (`2`)** (alte Kette via `_0`). |
| **`W` / `SHIFT` / `STRG`** | `+r14_w_fwd` / `+duck` | **`W`:** Forward + `0.33` + Post-Shot Restore. **`SPACE+2xSHIFT` / `ALT+SHIFT`:** Freihand-Schleichen (`Depth <= 5`). **`STRG`:** natives `+duck` (Spectator-Map!). **`M3`:** `+ctrl_duck` + Audio `0.66`. |
| **`B` / `N` / `B+SP`** | `+buy` / `+r14_n_jump_mode` | **`B`** = Kaufmenü + Sprung; **`B+SPACE`** tauscht Rollen von `B` & `SPACE` live; **`N`** = Duckjump ↔ Silent Jump + Status-Konsole; **`ALT+B`** = Erst-Sprung ↔ Wheel-Only. |
| **`3` / `4` / `1/2/5..0`** | `+r14_nade3/4` / `+item_*` | **`3`+Rad** = Flash/Smoke/Decoy · **`4`+Rad** = HE/Molotov · `1`=Gewehr, `2`=Pistole, `5`=C4, `6`=HE, `7`=Flash, `8`=Smoke, `9`=Molo, `0`=Decoy. |
| **`CAPS` / `G`** | `+dropbomb` / `+r14_g` | **`CAPS`:** Bombe drop · **`CAPS+MWUp`:** Nades einzeln drop · **`CAPS+G`:** Waffe drop · **`ALT+CAPS`:** aktuelle Waffe drop. **`G`:** Graffiti-Menü · **`SPACE+G`:** Fast-Graffiti. |
| **`R` / `H` / `T`** | `+r14_reload_radar` / `r14_vm_*` | **`R`:** Nachladen + Radarzoom · **`H`:** Viewmodel (`User` → `Proview` → `Trillview`) · **`ALT+H`:** HUD-Farbe · **`T` / `ALT+K`:** Waffenhand dauerhaft Rechts ↔ Links. |
| **`J` / `V` / `K` / `M`** | `+sens_j` / `r13_*` | **`J`:** 2. Pfeiltasten-Ebene (Sens) · **`V` / `K`:** Ingame-Voice (`SPACE+K` frei für Discord-PTT) · **`ALT+V`:** Clutch-Mode · **`M`:** Unsichtbarer Team-Mute. |
| **`ENTER` / `RCTRL` / Pfeile** | `r14_enter_act` / `arrows_*` | **`ENTER`** = Team-Chat · **`ALT+ENTER`** = All-Chat · **`RCTRL`** = Taktik Press/Release ↔ Hype All-Chat (+ `KP` Kombo-Hub) · **`ALT+Pfeile`** = Crosshair-Editor live. |
| **`TAB` / `I` / `EINFG` / `POS1`** | `+radarzoom` / `+r14_*` | **`TAB`** = Radarzoom + Voice-Ducking `0.11` · **`I`** = Live-Info (`ALT+I` = Anleitung) · **`EINFG`** = Hold Keymap + `<8ms` Refresh · **`POS1`** = `-faceit` (echte Namen/Avatare/Farben + Score + Vote). |
| **`F2` / `F3..F12` / Numpad** | `user_notes_mirror` / `r14_ftac_*` | **`F2` / `ALT+F2`** = 4-Ordner Notes-Mirror & Live-Reload · **`F3`/`F4`** = CT/T + `HF GL` · **`F5..F8`** = Standard-Setups (Fallback: Faceit) · **`F9..F10`** = Rush/Push · **`F11..F12`** = Eco (Fallback: Raten `F9..F12`) · **`NUM`** = `!allstar` · **`KP-`** = Konsole · **Numpad** = Kauf (`+ALT` = Drop). |

---

## Kapitel 2 — `SPACE` / `Q` / `E` Herzstück, Messer-Alias `0.21`, `B+SPACE` Swap & `N`

```mermaid
flowchart TD
  IN["R14 PRO Eingabe-Router (Depth <= 5 · 0.00ms SDL)"]
  IN --> SP["SPACE allein (+qys)<br/>Hold: Sens 0.405 + CSOBVA...<br/>Release: Sens 0.33 + cm_idle<br/>Bhop-Wheel aktiv · KEIN Waffenwechsel"]
  IN --> REST["Ohne SPACE (Ruhezustand)<br/>MWheelDown = AUS (nur 3/4 Rad)<br/>MWheelUp = Reload (Waffe bleibt)"]
  IN --> Q["Q allein (+qyq)<br/>Hold: Pistole (slot2)<br/>Release: best_weapon (slot1)"]
  Q --> QMW["Q + MWheelUp<br/>Pistole fest eingerastet (q_cancel)"]
  Q --> QE["Q halten + E<br/>Live-Toggle: Pistole <-> Messer (r14_qe_step)"]
  Q --> QSP["Q + SPACE (Depth <= 5)<br/>1. Q+SPACE = Messer (slot3 + 0.405)<br/>2. SPACE los = Pistole (slot2 + 0.33)<br/>3. Q los = Hauptwaffe (slot1 · HUD cl_hud_color 2)"]
  QSP --> KA["Messer-Alias: r14_knife_attax_021<br/>Ohne SPACE: ATTAX-Crosshair + Sens 0.21<br/>(opt_knife_attax_021_1/_0)"]
  IN --> BS["B + SPACE Live-Rollentausch<br/>r14_sb_swap_trigger<br/>Standard: SPACE=Bhop / B=Buy<br/>Getauscht: B=Bhop / SPACE=Buy"]
  IN --> NB["Taste N & ALT + B<br/>N: Duckjump <-> Silent + Status-Konsole<br/>ALT+B: Silent -> Duck -> Wheel-Only"]
```

---

## Kapitel 3 — Taste `E` (`+use_buy`) Kontext-Engine & Nach-Kauf Auto-Equip

### Eiserne `E`-Schutzregel (`0%` Blockade)
- `cl_use_opens_buy_menu 0` ist dauerhaft verriegelt: **`E` öffnet niemals das Kaufmenü!**
- In Source 2 steht `-use` zwingend als **Token #1** beim Loslassen (`alias "-use_buy" "-use;r14_e_cur_up"`) — kein Hängenbleiben beim schnellen Defuse-Faken oder Waffen-Aufheben.
- `r14_e_look_rel` sorgt dafür, dass `-lookatweapon` nur feuert, wenn `Q` nicht gehalten wird.
- Das Kaufmenü öffnet zuverlässig per **`B`**, **`ALT`** oder automatisch zum Rundenbeginn.

### 3 Kontexte bei Taste `E` (`+use_buy`)

| Kontext | Modus | Verhalten beim Drücken (Hold) | Verhalten beim Loslassen (Release) |
|:--------|:------|:------------------------------|:-----------------------------------|
| **1. `Q` wird gehalten** | `r14_qe_toggle_dn` | Live-Switch **Pistole ↔ Messer** (mit `SPACE`: Messer-Latch aktiv) | Kein `-lookatweapon`, kein Waffen-Reset |
| **2. `W` / `SHIFT` / Sneak-Latch** | `r14_e_door_dn` | **Reines `+use`** (`0` Waffenwechsel — Tür / Waffe vom Boden) | Reines `-use` (`#1`), sofort weiterkämpfen |
| **3. Stand / Ducken (`STRG`) NEU (`opt_e_flash_decoy_1`)** | `r14_e_stand_dn` | `+use` (`#1`) + **`<hand;slot3;slot8;slot7`** → **1. Flash (`7`) > 2. Smoke (`8`) > 3. Messer (`3`)** | `-use` (`#1`) + **`<hand;3;hand>;2;1;9`** → **1. Decoy (`9`) > 2. Hauptwaffe (`1`) > 3. Pistole (`2`)** |
| **3b. Stand ALT (`opt_e_flash_decoy_0`)** | Legacy R14-GOLD | `C4 (5) > Decoy (9) > Flash (7) > Messer (3)` | `Smoke (8) > Hauptwaffe (1) > Pistole (2)` |

> **Nach-Kauf Auto-Equip (`rdygo` / `r14_after_buy_equip`):** Nach jedem Kaufabschluss zieht die Config automatisch **1. Decoy (`slot9`)** oder **2. Smoke (`slot8`)** — fehlt beides im Inventar, fällt sie sauber auf **Messer (`slot3`, Off-Hand `<hand`)** zurück.

---

## Kapitel 4 — Sensitivity-Kurve (`Y-Scale 1.50`), Taste `J` (2. Ebene) & Audio/Voice-Kurve

### 4.1 Sensitivity-Werte (`4:3` Default · `Y-Scale 1.50` Lock)

| Zustand | Sensitivity | Trigger / Rückkehr |
|:--------|:------------|:-------------------|
| **Basis / Ruhe** | **`0.33`** | Standard, nach `SPACE`-Release, `W`-Druck oder `Q`-Reset |
| **`SPACE` Hold (NUR `SPACE`!)** | **`0.405`** | Aktiv solange `SPACE` gedrückt (+ `CSOBVA...` via `opt_sub_space_cross_1`); `opt_space_sens_0405_0` = `0.41` ALT |
| **`MOUSE1` Feuer** | **`0.205` (sticky)** | Bleibt aktiv bis `SPACE` (`0.405`), `Q` (`0.33`) oder `W` (`0.33`) |
| **Messer-Alias (`r14_knife_attax_021`)** | **`0.21`** | Aktiv mit Messer ohne `SPACE` + ATTAX-Crosshair (`opt_knife_attax_021_1`) |

- **`r14_y_lock`:** Verankert `Y-Scale` dynamisch (`4:3 = 1.50` · `16:9 = 1.00`) — verhindert zuverlässig den Y-Scale `2.0`-Bug.
- **Taste `J` (2. Pfeiltasten-Ebene, `opt_j_arrow_mode_1`):**
  - **Pfeil Hoch / Runter:** Basis-Sens zyklisch `[AUS] ↔ 0.25 ↔ 0.33 ↔ 0.50 ↔ 0.66 ↔ 0.75 ↔ 1.00` (bei `[AUS]` bleibt das eigene Crosshair auch beim Schießen 100 % fest).
  - **Pfeil Rechts:** Action-Sens für `Q` AN/AUS (`+1` Stufe über Basis-Sens).
  - **Pfeil Links:** Action-Sens für `SPACE` AN/AUS (`+1` Stufe über Basis-Sens).

### 4.2 Audio-, Voice- & Alt-Tab-Kurve

| Kanal / Taste | Pegel / Befehl | Wirkung |
|:--------------|:---------------|:--------|
| **`MOUSE3` (`+ctrl_duck`)** | `volume 0.66` | Schritt-Audio-Boost beim Ducken |
| **`+vol` (Standard aktiv)** | `volume 0.33` | Normaler Ingame-Pegel |
| **`-vol` (Leiser / `ALT`)** | `volume 0.22` | Gedämpfter Pegel |
| **`TAB` (Radarzoom)** | `snd_voipvolume 0.11` | Voice-Ducking beim Scoreboard/Radarzoom |
| **`M`** | `voip 0 <-> 0.5` | Unsichtbarer Team-Mute |
| **`ALT + V`** | `voice_modenable true; clutch_mode_toggle` | Behebt den CS2 Clutch-Mode-Bug |
| **`V` / `K`** | `+voicerecord` | Ingame-Voice (während `SPACE` ist **`K`** frei für Discord-PTT!) |
| **Alt-Tab Schutz** | `snd_mute_losefocus false` | Spielsound bleibt bei minimiertem CS2 voll hörbar |

---

## Kapitel 5 — Schleich-Toggle (`SHIFT`) State-Machine

```mermaid
stateDiagram-v2
  [*] --> Normal
  Normal --> DauerSchleichen: 1. ALT + SHIFT
  Normal --> DauerSchleichen: 2. SPACE + 2x SHIFT (+SPACE Run-Freigabe)
  DauerSchleichen --> Normal: Exit 1 · MOUSE1 (r14_shoot_sneak_hook -> -sprint)
  DauerSchleichen --> Normal: Exit 2 · SPACE Loslassen (-qys -> r14_space_sneak_up)
  DauerSchleichen --> Normal: Exit 3 · SHIFT erneut drücken & loslassen (r14_sneak_repress_dn)
  note right of DauerSchleichen
    +sprint eingerastet (r14_sneak_latch_on)
    E = Nur-Tür-Modus (0 Waffenwechsel)
  end note
```

---

## Kapitel 6 — Chat, Taktik- & Hype-Calls, `F2` Notes-Mirror & `F3..F12` IGL-Taktiken

### 6.1 Chat (`ENTER`), `RCTRL` & 4× Pfeiltasten (Press | Release + Ingame-Funksprüche)

- **`ENTER` / `KP_Enter`:** Team-Chat (`messagemode2`) · **`ALT + ENTER`:** All-Chat (`messagemode`).
- **`RCTRL` (Rechts-STRG):** Wechselt nahtlos zwischen **Modus 1 (Taktik Team-Calls)** ↔ **Modus 2 (Hype All-Chat)** + Numpad/F-Kombo-Hub (`user_tactics_fkeys.cfg` & `user_voice_calls.cfg`).
- **`opt_voice_calls_1` / `_0`:** Schaltet native CS2 Agenten-Funksprüche (14 Definitionen wie `CW.PepTalk`, `sticktog`, `go`, `followme`, `holdpos`, `CW.Sorry`) AN/AUS — Chat-Texte bleiben immer erhalten!

| Taste | Modus 1: Taktik (`say_team` · DRÜCKEN \| LOSLASSEN) | Modus 2: Hype (`say` · `RCTRL`) | Ebene 3: `ALT + Pfeile` (Crosshair-Editor) |
|:------|:----------------------------------------------------|:--------------------------------|:-------------------------------------------|
| **Pfeil Hoch** | **Paar 1:** `WE ARE BETTER` \| `PLAY TOGETHER` · **Paar 2:** `PUSH ALL TOGETHER` \| `NEVER STOP & MAKE REFRAGS` | Herz-Zyklus (4 Varianten im All-Chat) | Normal-Form (`Start-STD` / `0815` / `R12` / `user_ch1..5`) |
| **Pfeil Unten** | `HAVE FOCUS` \| `MAKE REFRAG` | `"GO BIG OR GO HOME!"` (Fullwidth) | ATTAX-Form |
| **Pfeil Rechts** | `DON'T SMALLTALK` \| `MAKE CALLS` | `"WINNER WINNER, CHICKEN DINNER!"` | ATTAX-Farbe |
| **Pfeil Links** | `DON'T PUSH` \| `PLAY POSITIONS` | `"EASY PEASY, LEMON SQUEEZY!"` | Normal-Farbe wechseln |

### 6.2 Rundenstart IGL-Taktik F-Tasten (`F3..F12` · Auto-Reset bei 1. `SPACE`-Release / `ALT`-Release)

| Taste | CT-Modus (`F3` = CT + `HF GL`) | T-Modus (`F4` = T + `HF GL`) | Standard-Fallback (nach 1. `SPACE`-Release) |
|:------|:-------------------------------|:-----------------------------|:--------------------------------------------|
| **`F2` / `ALT+F2`** | 4-Ordner Notes-Mirror (`user_notes_mirror.cfg`: Crosshairs, TS3, Discord, Notizen) | Live-Reload (`notes_reload`) | Identisch (`F2` = Anzeigen, `ALT+F2` = Reload) |
| **`F3` / `F4`** | CT aktiv + `HF GL` (`F4` schaltet auf T) | T aktiv + `HF GL` (`F3` schaltet auf CT) | `F3` = `HF GL` · `F4` = `GG` |
| **`F5`..`F8`** | `2-1-2` Default · `3-1-1` A-Heavy · `1-1-3` B-Heavy · `2-2-1` Mid-Control | `1-3-1` Default · Split A · Split B · Fake A → Rotate B | `STAY` / `SWITCH` / `GG` / `REPORT` |
| **`F9` / `F10`** | Fast Push A + Flash · Fast Push B / Mid | Rush A · Rush B (No Stop & Refrag) | `LOWRATE` / `RATE64` |
| **`F11` / `F12`** | Full Eco Stack A · Force/Half Stack B | Full Eco Fast A · Force/Eco Rush B / Mid | `RATE128` / `LANRATE` |

---

## Kapitel 7 — Crosshairs (`user_crosshairs.cfg`) & Modulare Alt/Neu-Schalter (`user_options.cfg`)

### 7.1 Start-Crosshairs, 0815-Alternativen & Dynamische `v1.33.7.008` Profile

| Profil / Alias | Stil & Parameter | Farbe / Outline | Sharecode (`cs2-v1-46C`) / Hinweis |
|:---------------|:-----------------|:----------------|:-----------------------------------|
| **1. `crossuser` (Start-STD)** | `style 1`, `gap 4`, `t 1`, `dot 1`, `recoil 0` | Neonrot `A=96`, Weiß `drawoutline 1` | Dynamischer Kreis (Standard) |
| **2. `attaxuser` (Start-ATTAX)** | `style 1`, `gap 18`, `recoil 1` | Neonrot `A=64`, Weiß `drawoutline 1` | Großer Kreis bei `MOUSE1` |
| **3. `cross0815` (STD 0815)** | `style 4`, `thick 7`, `len 1`, `gap 4`, `dot 0`, `t 0` | `155,255,0`, `drawoutline 2` | `CSLFiSrsGfOtuGQhNHt7fSGXSvftt6FU8O5KGtuSkpATyF` |
| **4. `ax_0815` (ATX 0815)** | `style 7`, `gap 18`, `t 1`, `recoil 1` | Neonrot `A=64`, Outline `A=64` | `CSTqfGjoQ3RevNnPedftu6iTGc3PYaFPpVv7niGPfAM82a` |
| **5. `crossr12` / `ax_r12`** | `style 4`, `gap 1`, `len 255`, `t 1` | `173,242,76`, `drawoutline 2` | Klassisches Vollbild-T in Hellgrün |
| **6. `crossdot` / `crosscross`** | `len 3/2`, `thick 2`, `gap 2/1` | `173,242,76`, `drawoutline 2` | Ohne Kreis + 5 freie Slots `user_ch1..5` |
| **NEU: Post-Shot (`opt_postshot_cross_1`)** | `style 1`, Rot, `drawoutline 2` | Aktiv nach `MOUSE1` Release | `CSH8zeBWBNJswKDHBkprsDzuiYrYLqixknA83HG2tS724T` (bis `SPACE`/`Q`/`W`) |
| **NEU: SPACE-Move (`opt_sub_space_cross_1`)** | `style 2`, `gap -57`, `len 255` | Aktiv solange `SPACE` gehalten | `CSOBVAa3zJrthBE9S3RQCeRrQ7RjoOAoD55HMs9iJUsfLW` (+ Sens `0.405`) |
| **NEU: Messer (`r14_knife_attax_021`)** | ATTAX-Crosshair + Sens `0.21` | Aktiv bei Messer ohne `SPACE` | `cl_show_observer_crosshair 0` bleibt 100 % geschützt |

### 7.2 Modulare Alt/Neu- & Subfunktions-Schalter (`cfg/user/user_options.cfg`)

In der CS2-Konsole oder über das Suite-Popup (**`CS2 BINDS & SUBFUNKTIONEN`** ↔ `/api/cfg-options`) jederzeit einzeln schaltbar — Standard beim Start ist **`_1` (NEU `v1.33.7.008`)**:

| Schalter / Master-Befehl | Standard | Wirkung (`_1` NEU / `_0` ALT / `_2`) |
|:-------------------------|:---------|:-------------------------------------|
| **`opt_preset_v008_new`** | Master | Aktiviert alle `v1.33.7.008` Neu-Funktionen + Tick `1` + Ragdolls `1` |
| **`opt_preset_v007_old`** | Master | Kompletter Fallback auf `R14-GOLD v1.33.7.007` (`0.41` / Smoke / Direkt) |
| **`leeted_opts`** | Status | Zeigt den aktiven Status aller modularen Schalter in der Konsole |
| **`opt_attax_chain_1` / `_0`** | **`_1`** | `+attack` → `crosshair 0` → ATTAX → `crosshair 1` zuletzt / `_0` direkt |
| **`opt_postshot_cross_1` / `_0`** | **`_1`** | Post-Shot `CSH8ze...` bis `SPACE`/`Q`/`W` / `_0` sofort `cm_idle` |
| **`opt_space_sens_0405_1` / `_0`** | **`_1`** | `SPACE`-only `0.405` → Release `0.33` / `_0` `0.41` ALT |
| **`opt_sub_space_cross_1` / `_0`** | **`_1`** | Subfunktion: `SPACE` Move-Crosshair `CSOBVA...` AN / AUS |
| **`opt_knife_attax_021_1` / `_0`** | **`_1`** | Messer Kombi-Alias `r14_knife_attax_021` (ATTAX + `0.21`) AN / AUS |
| **`opt_sub_knife_sens_1` / `_0`** | **`_1`** | Subfunktion: Messer-Sens `0.21` AN / AUS |
| **`opt_sub_knife_cross_1` / `_0`** | **`_1`** | Subfunktion: Messer ATTAX-Crosshair AN / AUS |
| **`opt_e_flash_decoy_1` / `_0`** | **`_1`** | `E` Stand NEU (Hold Flash>Smoke, Rel Decoy>Waffe) / `_0` R14-GOLD |
| **`opt_sub_e_hold_flash_1` / `_0`** | **`_1`** | Subfunktion E-Hold: `Flash(7)>Smoke(8)>Knife(3)` / `_0` `C4>Decoy>Flash>Knife` |
| **`opt_sub_e_rel_decoy_1` / `_0`** | **`_1`** | Subfunktion E-Release: `Decoy(9)>Primary(1)>Pistol(2)` / `_0` `Smoke>Primary>Pistol` |
| **`opt_extra_tick_0` / `_1` / `_2`** | **`_1`** | `cl_net_buffer_ticks` (`0` / `1` STD / `2`) + **paralleler Windows TCP/MMCSS Sync** |
| **`opt_ragdolls_kills_0` / `_1`** | **`_1`** | `cl_predict_kill_ragdolls` (`1` AN STD Client-Prediction / `0` Server) |

---

## Kapitel 8 — Granaten, Viewmodel, Hand, Donate, Desktop Suite, Backup-Tresor & Schnellstart

### 8.1 Granaten (`3`/`4`), `CAPSLOCK`/`G`, Viewmodel (`H`), Hand (`T`) & Donate (`ALT`)

- **`3` + Mausrad:** Non-Damage Zyklus (`Flash → Smoke → Decoy`, Rückwärts-Fallback + `+lookatweapon`).
- **`4` + Mausrad:** Damage Zyklus (`HE ↔ Molotov`, funktioniert auch mit nur 1 Granate).
- **`CAPSLOCK`:** C4 droppen (Fallback Smoke/Decoy/Flash) · **`CAPSLOCK + MWUp`:** Granaten einzeln droppen (`r14_drop_one_nade`) · **`CAPSLOCK + G`:** Waffe droppen · **`ALT + CAPSLOCK`:** aktuell gehaltene Waffe droppen.
- **`G`:** Graffiti-Menü Latch · **`SPACE + G`:** Fast-Graffiti Instant-Spray.
- **`R`:** `+reload` + `+radarzoom` (Loslassen = beides AUS).
- **`H`:** Viewmodel-Zyklus **1. User** (`cfg/user/moddleview/user_modelview.cfg`) → **2. Proview** (`FOV 68, X -2, Y -2, Z -1.5`) → **3. Trillview** (`FOV 65, X 2.5, Y 1.5, Z -1.5`) · **`ALT + H`:** HUD-Farbe.
- **`T` / `ALT + K`:** Waffenhand dauerhaft Rechts ↔ Links (alle Waffen-, Messer- & Granaten-Wechsel werden mitgeswitcht!).
- **`ALT`:** Hand-Animation (`switchhands`) + Donate-Buymenu (`cl_buywheel_donate_key 1` + Numpad Auto-Drop) · **`ALT + Y/X/C/F`:** Direktkauf Smoke / Molo / HE / Flash.

### 8.2 Desktop Suite (`desktop-app/`), Backup-Tresor (`startup/`) & `LEETERM[TUI] :1337`

| Komponente | Highlights in `v1.33.7.008[beta]` |
|:-----------|:------------------------------------|
| **Desktop Suite (Modulares 12-Spalten Layout)** | Responsives 12-Spalten-Dashboard & Overlay (`1024×768` bis `2560×1440` inkl. `1280×960` 4:3 ohne abgeschnittene Buttons), **44-Zeilen-Telemetrie-Board** (Hardware, Kernel, Netcode/AFD, Maus/GPU, CS2/Backup), **`+ PROFIL ERSTELLEN` + Diff-Guard Modal**, Popup **`CS2 BINDS & SUBFUNKTIONEN`**, NVIDIA Profile Inspector (`BIG Clan se0rFPS`, `EnableGR535=0`, `EnableLowLatencyMode=1`), `fps_max 999`. |
| **Paralleler Windows Netcode-Sync** | Umschalten von CS2-Tick (`0/1/2`) synchronisiert Windows TCP/MMCSS (`NetworkThrottlingIndex`, `TcpAckFrequency`, `TcpNoDelay`, `TcpDelAckTicks`); Umschalten von Rate (`LOW..ULTRA`) synchronisiert parallel AFD/TCP Send-/Receive-Windows (`64..512 KB`, MTU `1420`). |
| **Game-Feeling Backup-Tresor (`Documents\LEETED_BACKUPS\`)** | [`startup/GameFeeling_Backup_Restore.bat`](startup/GameFeeling_Backup_Restore.bat) (`[1]`..`[9]`: Registry, Netcode, Maus, Game-Feeling, ALLES, 1:1 MouseFix-Generator, `RESTORE_ALL.bat`, CS2 CFG & Suite) + [`desktop-app/scripts/LEETED_Backup.ps1`](desktop-app/scripts/LEETED_Backup.ps1) & `/api/backups`. |
| **`LEETERM[WEB]™*` (`TuiCss` :1337)** | Separates Repo [`7IKED/LEETERM-WEB-TM`](https://github.com/7IKED/LEETERM-WEB-TM): Offline **`TuiCss`** Terminal-Workstation & Live Tablet Companion, **Duck Search** + `/cfg`-Filter, `[ESC]` Slide-Up Drawer, 44-Zeilen-Telemetrie, LAN/Tablet-Sync. |
| **4-Ordner Notes-Mirror (`notes/`)** | `notes/01_AKTIV/P-LEETED-GAMER-NOTES.md` → [`notes/SYNC_NOTES_TO_CFG.py`](notes/SYNC_NOTES_TO_CFG.py) → `cfg/user/user_notes_mirror.cfg` (`F2` / `ALT+F2`). |

### 8.3 Schnellstart & Verifikation (PowerShell)

```powershell
# 1. Config-Stress-Test & Depth<=5 Simulator (erwartet: passed: true, 87/87 Dateien, 0 Fehler)
powershell -NoProfile -ExecutionPolicy Bypass -File .\STRESS_TEST_R14_CFG.ps1 -CfgRoot .\cfg

# 2. Voll-Audit (Aliases, Binds, #info, Overrides)
powershell -NoProfile -ExecutionPolicy Bypass -File .\AUDIT_R14_CFG.ps1

# 3. Runtime console.log Pruefer (-condebug in CS2)
powershell -NoProfile -ExecutionPolicy Bypass -File .\ANALYZE_CS2_LOG.ps1

# 4. Notes -> F2 CFG-Mirror synchronisieren
python .\notes\SYNC_NOTES_TO_CFG.py
```

### 8.4 Schnell-Checkliste vor dem Matchstart

1. **Config & Schalter:** Im Spiel `I` oder `leeted_opts` prüfen (`SPACE 0.405`, ATTAX-Chain, Post-Shot `CSH8`, Knife `0.21`, `Tick=1`, `Ragdolls=1`).
2. **Refresh & Notes:** `EINFG` = `R14_REFRESH.cfg` (`<8ms`) · `F2` / `ALT+F2` = 4-Ordner Notes-Mirror & Live-Reload.
3. **Backup & Suite:** Snapshot in `Dokumente\LEETED_BACKUPS` aktuell, Suite Funktions-Popup & `LEETERM[TUI] :1337` bereit.

---

*LΞΞ7ΞÐ™ R14 PRO (`v1.33.7.008[beta]`) · Eine DEVKiTZ™ Entwicklung · Owner: 777 (`7IKED`)*
