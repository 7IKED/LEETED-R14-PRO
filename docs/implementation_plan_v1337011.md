# Implementierungsplan — LEETED™ R14 PRO & DEVKiTZ™ `v1.33.7.011[beta]`

> **Prinzip:** 90/10-Regel (`§30`) — nichts entfernen, alles Bewährte aus `v1.33.7.010[beta]` bewahren und gezielt optimieren.  
> **Release:** `v1.33.7.011[beta]` · **Engine-Baseline:** `R14-GOLD-2026-12-12`

---

## 1. Zielbeschreibung

1. **`+lookatweapon`-Schutz:** Inspect (`+lookatweapon` / `look1`) ausschließlich auf **Granaten (`slot6..10`)**, **C4-Bombe (`slot5`)** und **Messer (`slot3`)** — niemals auf **Gewehr (`slot1`)** oder **Pistole (`slot2`)**.
2. **`MOUSE4` 180°-Hold & Rückdrehung:** Drücken dreht exakt **`+180°`**, Loslassen dreht exakt **`-180°`** zurück (`yaw = ±180 / (sens * 0.022)`), live gekoppelt an jede aktive Sens-Stufe (`Normal`, `ATTAX`, `SPACE`, `Messer` + eigene Werte), schaltbar über `opt_mouse4_180_hold_1/_0`.
3. **Bidirektionale Auswahl (`◀` / `▶`) für Crosshairs & Sensitivity:** Ingame per Vorwärts-/Rückwärts-Aliase (`CROSS_MENU.cfg` & `01_sens_j.cfg`) sowie im Main Hub (`index.html`) und Tablet Companion (`LEETERM_WEB_TM/index.html`) mit **`★ PRO-STD`** vs. **`✎ EIGENE`** Kennzeichnung und sofortiger Übernahme eigener Werte.
4. **Autodidaktische UI/UX & InfoPopovers (`i`):** 4-Kachel Schnell-Orientierungsleiste, Erklärtexte je Slot/Stufe, dynamische `DkZ_LEETED` InfoPopovers (`INFO_TOPICS`).
5. **Fix des Overlay-Scroll- & Abschneide-Bugs an der Crosshair-Leiste:**
   - `grid-auto-rows: max-content` in `dkz-12-Spalten Modul-Layout.css` und `main#suiteGrid` (beseitigt `0px`/`1px` Track-Kollaps und `118px` Überlappung zwischen Backup- und Crosshair-Leiste).
   - Nahtloses Wheel-Chaining über innere Scroll-Spalten (`.dkz-gs-body`).
   - `#ltdevDockHint` über `.lt-ticker` (`bottom: 30px`) positionieren.

---

## 2. Geplante Änderungen

| Komponente | Datei(en) | Änderung |
|:--|:--|:--|
| R14 `LOOK+` Schutz | `core/03_weap_qe.cfg`, `R14_SENS_RULES.cfg`, `R14_FIXED_INPUT.cfg`, `core/04_nade_34.cfg` | `-lookatweapon;look0` auf `slot1`/`slot2`, `slot5;+lookatweapon` aus `r14_qe_to_pistol` entfernt, `slot3;` Fallback in Granaten & `>c4`/`he`/`flash`/`smoke`/`deco`/`molo` |
| `MOUSE4` 180° Hold | `core/00_kern.cfg`, `core/01_sens_j.cfg`, `R14_FIXED_INPUT.cfg`, `user/user_sens_stages.cfg`, `user/user_options.cfg`, `feature-map.json`, `leeterm-server.js` | Dynamische `r14_yaw_dn_*` / `r14_yaw_up_*` Pointer, `bind "mouse4" "+r14_m4_180"`, `opt_mouse4_180_hold_1/_0` |
| Bidirektional Ingame | `CROSS_MENU.cfg`, `core/01_sens_j.cfg` | Rückwärts-Zeiger `cm_np`, `cm_ap`, `cm_ncprev`, `cm_acprev`, `ch_*_prev/next`, `cm_edit_rev`, `sens_mode_prev/next` |
| Scroll-Fix & UI/UX | `dkz-12-Spalten Modul-Layout.css`, `app/renderer/index.html`, `app/renderer/gamemode.html`, `LEETERM_WEB_TM/index.html` | `grid-auto-rows: max-content`, Wheel-Chaining, `#ltdevDockHint`, 4-Kachel Schnell-Orientierung, `◀`/`▶` Buttons, `★ PRO-STD` / `✎ EIGENE`, InfoPopovers, `v1.33.7.011[beta]` |

---

## 3. Verifikationsplan

- **Syntax/AST:** `node --check`, Inline-JS VM-Check, HTML-Tag-Balance, PowerShell 5.1 AST + BOM.
- **CFG Gates (Staging & Live CS2):** `STRESS_TEST_R14_CFG.ps1` (`passed: true`), `analyze_and_score_cfg.py` (`100/100`).
- **Spezial-Simulator (`verify_v011_cfg.py`):** 0 Fälle von `+lookatweapon` auf `slot1`/`slot2` (volles & Minimal-Inventar), `MOUSE4` `+180°`/`-180°` über alle Sens-Stufen inkl. Wechsel mid-hold (`|Err| < 0.01°`), bidirektionale Zyklen.
- **Playwright Chrome E2E (`e2e_v011_verify.py`):** `1920x1080`, `1280x960`, `1200x900`, `960x720`, `800x600` mit befüllten Spalten, `0px` Überlappung, echtes Mausrad-Scrollen bis `sens3Bar`, `◀`/`▶` Auswahl, eigener Sens-Wert (`0.375` -> `±21818.18`), InfoPopover-Klick, 5 Screenshots visuell geprüft.
- **Release:** Spiegeln, Electron-Neustart, Walkthrough, Handoff-Update (`Projekt-Gedächtnis.md`/`System-Gedächtnis.md`/`07_UNIVERSAL_ENGINE_HANDOFF_UND_SKILLS`), lokale Git-Commits (`C:\DEVKiTZ`) + SSH-Push der beiden öffentlichen Repos (`7IKED/LEETED-R14-PRO`, `7IKED/LEETERM-WEB-TM`).
