# Implementierungsplan — LΞΞ7ΞÐ™ R14 PRO & DEVKiTZ™ Suite `v1.33.7.013[beta]`

> **Prinzip:** 90% Recherche & Architektur, 10% präziser Umbau (nur ausbauen, Bewährtes erhalten).
> **Status:** Umgesetzt & verifiziert (`2026-12-28`).

---

## AP-1 — Bereinigte Overlay- & Modul-Layout-Beschriftung
- **`dkz-12-Spalten Modul-Layout.js`:** Standard-Labels auf `LAYOUT · EDIT ON` / `LAYOUT · LOCKED` (mit `.gm-lbl`-Span-Erhalt für SVG-Icons) und Log-Texte auf `Modul-Layout ...` umgestellt.
- **`app/renderer/gamemode.html` & `LEETERM_WEB_TM/gamemode.html`:** Auf `v1.33.7.013[beta]` aktualisiert, `user-select: text !important` für Inputs gesetzt.
- **`app/main.js`:** Cache-Buster `{ query: { v: '1.33.7.013' } }` für `gameModeWin.loadFile(...)`.

## AP-2 — Crosshair Sharecode Paste & Multi-Format Decoder
- Globale Textauswahl/Einfügefreigabe (`user-select: text !important`) auf `input, textarea, select`.
- Exakter **Valve CS2 46-Zeichen `CS...` (32-Byte Base57)** Decoder & Encoder (`decode_two_crosshairs.py` Byte-Layout), korrigierter **18-Byte `CSGO-xxxxx-...`** Decoder sowie Parser für rohe **`cl_crosshair*`** Konsolenzeilen.
- `[PASTE]`-Button, `onpaste`/`Enter` Auto-Decode und Style-Auswahl `[0, 1, 2, 3, 4, 5, 7]` in Main Hub, Tablet Companion und `notes/SYNC_NOTES_TO_CFG.py`.

## AP-3 — Spezial-Crosshairs & ATTAX AUS + 7 Alternative User-Crosshairs (`ALT+↓` / `ALT+→`)
- Neue CFG: `cfg/user/user_alt_crosshairs.cfg` (7 editierbare Slots `r14_uch1..7`, bidirektionaler Ring Depth 4, `cm_edit_alt7`, flaches `opt_special_attax_off_1` / `_0` mit `Depth <= 5`).
- Einbindung in `cfg/leeted/R14.cfg`, `cfg/user/user_options.cfg`, `feature-map.json`, `R14_DASHBOARD_LOCK.cfg` und `user_tablet_live.cfg` (`F12`/`ROLLEN`).
- `/api/crosshairs` abwärtskompatibel erweitert (`specialAttaxOff` + `altSlots`), gespeicherte User-Slots (`START_CROSSHAIRS_5SLOT.json`) bleiben 100% erhalten.

## AP-4 — Sofortige Hover-Info-Popups auf Startparametern
- Alle 20 Launch-Flags, Quick-Chips, `3× MOUSEFIX + RAW`, Dropdowns (`-threads`, Hz/FPS, `+exec`, Auflösung, Preset, Reflex, Kontrast), Darstellungs-Tasten, Tick/Ragdolls & Eingabefeld in `#tourLaunchVideo` (Desktop Hub) und `#gsLaunchMask` (Tablet Companion) mit `#dkzBarTooltip` / `#tabHoverTip` verbunden.

## AP-5 — 16-Frame Master Presentation (`v1.33.7.013[beta]`)
- `LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.{html,pdf,_HELL.pdf}` mit animiertem CS2 Pro-Gaming `<canvas id="leeted-pro-bg">`, 3 Live-Themes (`Dunkel`/`Hell`/`Matrix`), inline SVGs, Keycap-Map & Verifikations-Matrix.

## AP-6 & AP-7 — Vollständiges Repo, Weitergabe-Paket & Drive-Übergabe
- Selbstständiges `LEETED_R14_PRO_REPO` (`cfg/`, `desktop-app/`, `tablet-companion/`, `startup/`, `skills/`, `docs/`, `VERIFY_REPO_INTEGRITY.py`, `UPLOAD_UND_RELEASE_ANLEITUNG.md`, `README.md`) + Release `v1.33.7.013-beta`.
- Aktualisiertes Weitergabe-Paket (`C:\Users\BAZE²\Documents\CS\Neuer Ordner (4)\`) + Google-Drive-Spiegel & öffentliche Read-Only-Freigabe.
