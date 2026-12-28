# Walkthrough — LΞΞ7ΞÐ™ R14 PRO & DEVKiTZ™ Suite `v1.33.7.013[beta]`

> **Stand:** `2026-12-28` · **Baseline:** `R14-GOLD-2026-12-12` · **90/10-Regel eingehalten** (gespeicherte User-Crosshairs `rgb=(158,245,50)` 100% erhalten).

---

## 1. Umgesetzte Verbesserungen & Fixes (`v1.33.7.013[beta]`)

| Bereich | Ergebnis | Verifikation |
|:--------|:---------|:-------------|
| **Bereinigtes GameMode-Overlay** | `LAYOUT · LOCKED` / `LAYOUT · EDIT ON` statt alter Labels, `LEETERM_WEB_TM/gamemode.html` synchronisiert, Cache-Buster in `main.js` | `0` Treffer über alle 6 HTML/HTTP-Ansichten |
| **Multi-Format Sharecode-Decoder** | `user-select: text !important`, `[PASTE]`-Button, `onpaste` + `Enter`, exakter **CS2 46C (`CS...`)** Decoder/Encoder, **18B `CSGO-...`** & **`cl_crosshair*`** Parser | Alle 5 realen CS2-Codes + `CSGO-` + Console + Roundtrip `PASS` |
| **Spezial/ATTAX-AUS + 7 User-CH** | `opt_special_attax_off_1/_0` (flach `Depth <= 5`) + `user_alt_crosshairs.cfg` (`ALT+↓` zurück / `ALT+→` vor) in Hub, Tablet & API | `alt=7`, `paused=4`, `dryRun` API `PASS`, `LOOK_LEAKS=0` |
| **Startparameter Hover-Popups** | Sofortige Erklär-Popups (`#dkzBarTooltip` / `#tabHoverTip`) mit Titel, Erklärung, Empfehlung & Live-Status | Desktop Hub & Tablet Hover `PASS` |
| **16-Frame Master Presentation** | HTML + Dunkel-PDF (`1.59 MB`, 16 S.) + Hell-PDF (`1.51 MB`, 16 S.) mit animiertem CS2-Canvas & 3 Themes | `0` Overflows, `0` Fehler, `fonts: loaded` |

---

## 2. Verifikationsergebnisse (ehrlich & vollständig)

- **`analyze_and_score_cfg.py`:** **100/100** Staging (`92` Dateien) & **100/100** Live (`117` Dateien) · `BOM=0`, `MultiActionConflicts=0`, `SneakShootOK=True`.
- **`e2e_v013_verify.py` (Playwright Chrome/Edge):** **26/26 PASS**, `0` Page-Errors.
- **`STRESS_TEST_R14_CFG.ps1`:** `0` BOM, `0` oversized, `0` longAliases, `0` runtimeBinds, `0` missingInfo, `0` orphanPlus, `0` missingReqs. Einziger Hinweis: `00e_StartCrosshair_DynamicCircle_HalfShadow: style=7` — exakt weil dein eigenes gespeichertes Slot-1-Crosshair in `user_start_crosshairs.cfg` `style=7` ist (bewusst nicht überschrieben!).
- **Legacy `RUNASADMIN`-Hinweis:** `0` Treffer auf `LEETED Setup v1.33.7.77.exe` / `cs2.exe`. Ein alter Eintrag existiert auf `C:\Users\BAZE²\Desktop\CS2-ProGaming-Optimizer\LEETED Setup.exe` (Desktop blieb gemäß Sicherheitsregel unangetastet).
- **Pre-existing CFG-Größenhinweis:** `01_sens_j.cfg`, `CROSS_MENU.cfg`, `R14_STATE_1/2.cfg` (`36.8–40.6 KB`, `< 48 KB` Cbuf-Check in `STRESS_TEST`) & `infoconsole_2/3/4.cfg` (`296–317 B` Echo-Zeilen) unverändert aus Vorversionen.

---

## 3. Visuelle Nachweise

````carousel
![16-Frame Master Presentation — Frame 01 (Dunkel)](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_pres_frame01_dark.png)
<!-- slide -->
![16-Frame Master Presentation — Frame 04 Sensitivity FSM](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_pres_frame04_sens.png)
<!-- slide -->
![16-Frame Master Presentation — Frame 06 Matrix Theme](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_pres_frame06_matrix.png)
<!-- slide -->
![16-Frame Master Presentation — Frame 10 Keycap Map (Hell)](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_pres_frame10_light.png)
<!-- slide -->
![Bereinigtes Game Mode Overlay — LAYOUT · LOCKED](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_gamemode_clean.png)
<!-- slide -->
![5+7 Crosshair Board mit Spezial/ATTAX-AUS & Sharecode-Decoder](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_crosshair_5plus7.png)
<!-- slide -->
![Startparameter Hover-Info-Popup (-noforcemaccel)](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_launch_hover_popup.png)
<!-- slide -->
![Tablet Companion — 5+7 Crosshairs & Hover-Popup](C:/Users/BAZE²/.gemini/antigravity/brain/7a8d2802-8144-4c70-a951-9b483c2e93c9/v013_tablet_5plus7.png)
````
