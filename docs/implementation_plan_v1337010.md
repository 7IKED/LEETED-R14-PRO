# Implementierungsplan — LEETED™ R14 PRO & DEVKiTZ™ `v1.33.7.010[beta]`

**Modus:** `/plan` + `/goal` + `/superpowers` · **Prinzip:** 90/10-Regel (`§30` — 90 % bewährte Engine/Suite unangetastet lassen, nur gezielt ausbauen & chirurgisch korrigieren) · **Baseline:** `R14-GOLD-2026-12-12` / `v1.33.7.009[beta]`

---

## Schritt 1 — CS2 R14 PRO CFG Chirurgische Upgrades (`cfg/`)
1. **`F1` & `F2` Unbind für natives CS2-Voting:** Explizite `unbind "f1"`, `unbind "scancode58"`, `unbind "f2"`, `unbind "scancode59"` in `R14_FIXED_INPUT.cfg`; Notes-Mirror (`r14_f2_cur`) verlustfrei auf `PAUSE` (`scancode72`) + Konsole (`notes`).
2. **Feste Ingame-Taste für Tablet Live-Sync (`F12` links neben `DRUCK` + `ROLLEN` rechts neben `DRUCK`):**
   - `cfg/user/user_tablet_live.cfg` + `alias "r14_tablet_sync" "exec user/user_tablet_live.cfg"`.
   - `F12` (`scancode69`) im Normalbetrieb & am Rundenstart auf `r14_tablet_sync` (Eco-Call bleibt über `RCTRL+F12` & `F11` erhalten), zusätzlich `SCROLLLOCK` (`scancode71`) fest auf `r14_tablet_sync`.
3. **`SPACE + Q` Waffen-DFA Fix:** `Q` allein = Pistole; `SPACE + Q` = Messer; **`Q` loslassen (auch bei gehaltenem `SPACE`)** = sofort `best_weapon` (Hauptwaffe, Fallback Pistole) + SPACE-Sens/Crosshair-Erhalt solange `SPACE` gehalten ist.
4. **Taste `E` C4-Bombe im Look-Modus:** `slot5;+lookatweapon` im Stehen (`r14_e_hold_new`), beim Laufen/Schleichen (`r14_e_door_dn/up`) und bei `Q+E` (`r14_qe_to_knife/pistol`), beim Loslassen `-lookatweapon` + Rückkehr auf Waffe.
5. **3-Bit HUD-Farb-Zustandsautomat (`FIRE × SPACE × Q`):** 8-Zustands-Bitmaske (`r14_hud_st0..st7`, `Depth <= 4`) — HUD bleibt Rot (`6`), bis alle 3 losgelassen sind; erst dann Rückkehr zu Standard (`hh_saved`).
6. **3-Stufen Sensitivity CFG (`cfg/user/user_sens_stages.cfg`) & 5-Slot Crosshair Per-State `AN/AUS`:** Eigene Werte & Schalter pro Stufe + Master-Toggle.

## Schritt 2 — Backend APIs & LAN-Freigabe (`leeterm-server.js` & `LEETED_Engine.ps1`)
- Version `v1.33.7.010[beta]`.
- `isTrustedLanOrLoopback(req)` für LAN-Tablet-Steuerung (`/api/crosshairs`, `/api/sens-profiles`, `/api/cfg-options`, `/api/settings`, `/api/profiles`, `/api/server-picker`, `/api/launch`, `/api/gamemode`, `/api/adaptive-3x`); **`/api/cmd`, `/api/open-cmd` und `POST /api/backups` bleiben strikt Loopback (`127.0.0.1`)!**
- Neue Endpunkte `GET/POST /api/sens-profiles`, `GET/POST /api/cfg-options`, `GET/POST /api/server-picker`, erweitertes `GET/POST /api/crosshairs` (`enabled`, `quickApply`, `writeTabletLiveCfg()`).
- Idempotente Windows-Firewall-Regel `LEETED_LEETERM_LAN_1337` (TCP `1337`, Private/Domain).

## Schritt 3 — Tablet / Handy 12-Spalten Modul-Layout Landing Page (`LEETERM_WEB_TM/index.html`)
- 12-Spalten Live Companion Hub mit lokalem `dkz-12-Spalten Modul-Layout.css` / `dkz-12-Spalten Modul-Layout.js`:
  - Widget A: Live Crosshair 1-Tap Switcher & 5-Zustands-Board mit `AN/AUS`.
  - Widget B: 3-Stufen Sensitivity Deck (`AN/AUS` + Slider/Stepper).
  - Widget C: Startparameter-Maske & Profil-Switcher.
  - Widget D: Taktik-Board (7 Maps) & CS2 Server Picker Remote.
  - Widget E: LEETERM Duck Search, `/cfg`-Katalog & einklappbare Telemetrie.

## Schritt 4 — Main Hub UI (`app/renderer/index.html` & `dkz-leeterm-drawer.js`)
- Dynamischer Offline-ISO-18004-QR-Code für `http://<LAN-IP>:1337/` im `#tabletQrModal` (mit Umschalter zu GitHub Cloud Preview).
- 5-Slot Crosshair Board mit `AN/AUS` pro Karte + kompakter 3-Stufen Sensitivity Leiste & Sync-Key-Anzeige.
- Strukturierte Startparameter-Baukasten-Maske (2-Wege-Sync mit `#lvLaunchInput`).
- Gegenläufig einklappbare Spalten: Links (`suite-sys` `◀`) & Rechts (`suite-right` `▶`) + innere Accordions.
- `[ESC]` Drawer mit 3 Submenü-Tabs: `[1] CMD.EXE KONSOLE`, `[2] LIVE-PROTOKOLL (LOG)`, `[3] TABLET QR & LIVE-SYNC`.

## Schritt 5 — Mirror-Sync & Live-App Neustart
- Spiegelung Staging -> Live CS2 (`opt_kontrast_verdeckung_0` in Live bewahren!), `LEETED_R12_PRO_CFG`, `LEETED_R14_PRO_REPO`, `04_SYSTEM\LEETED_Setup_v1.33.7.008`, `leeted-setup-v1.33.7.77`, `LEETERM_WEB_TM`.
- Admin-Restart `DEVKiTZ_LEETED_v1_33_7_77_Admin_Boot` + Prüfung `:1337` auf `127.0.0.1` und LAN-IP.

## Schritt 6 — Verifikation, Walkthrough & Git-Commits
- `STRESS_TEST_R14_CFG.ps1`, `analyze_and_score_cfg.py`, Python `FullSim(depth_limit=5)` (`verify_v010_cfg.py`).
- Playwright E2E Desktop (`1920×1080`, `1200×900`) & Tablet/Handy (`1024×768`, `390×844`) + visuelle Screenshot-Prüfung.
- `walkthrough.md` aktualisieren, lokale Git-Commits in `C:\DEVKiTZ` (KEIN Push!), Secret-Scan + Push für `LEETED-R14-PRO` & `LEETERM-WEB-TM` (`v1.33.7.010-beta`).
