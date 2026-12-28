# LΞΞ7ΞÐ™ R14 PRO — CS2 Source 2 Config-Engine & Desktop Suite (`v1.33.7.013[beta]`)

> **LΞΞ7ΞÐ™ | Eine DkZ™ Entwicklung.** · **Engine Baseline:** `R14-GOLD-2026-12-12` · **Score:** `100/100` (`92` CFGs, `0` BOM, `0` Multi-Action-Konflikte)

Vollständiges, eigenständiges Repository mit CS2 Source-2 Config-Engine, Electron Desktop Suite, LAN Tablet Companion (`:1337`), Windows Kernel-/Backup-Skripten, 11 Skills und der **16-Frame Master Presentation** (Dunkel / Hell / Matrix).

---

## Schnellstart & Dokumentation

- **Interaktive 16-Frame Master Presentation:** [`docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.html`](docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.html) · [Dunkel-PDF](docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.pdf) · [Hell-PDF](docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013_HELL.pdf)
- **Zentraler Übergabe-Index:** [`00_START_HIER_WEITERGABE.md`](00_START_HIER_WEITERGABE.md)
- **Upload- & Release-Anleitung:** [`UPLOAD_UND_RELEASE_ANLEITUNG.md`](UPLOAD_UND_RELEASE_ANLEITUNG.md)
- **Integritäts-Check:** `python VERIFY_REPO_INTEGRITY.py`

---

## Highlights in `v1.33.7.013[beta]`

1. **5 + 7 Crosshair-Engine & Spezial/ATTAX-AUS:** Master-Schalter `opt_special_attax_off_1/_0` (pausiert ATTAX, Post-Shot, SPACE & Messer-Crosshairs für statisches Fadenkreuz) und belegt **`ALT+↓`** (zurück) / **`ALT+→`** (vor) mit **7 eigenen alternativen User-Crosshairs** (`cfg/user/user_alt_crosshairs.cfg`, Ring `Depth 4`).
2. **Multi-Format Sharecode-Decoder & Paste-Fix:** `user-select: text`, `[PASTE]`-Button, `onpaste`/`Enter` Auto-Decode für **Valve CS2 46-Zeichen `CS...`**, **18-Byte `CSGO-xxxxx-...`** und rohe **`cl_crosshair*`** Konsolenbefehle inkl. 46C-Encoder.
3. **Startparameter Hover-Info-Popups:** Alle 20 Flags (inkl. `3× MOUSEFIX + RAW`), Chips, Dropdowns und Darstellungs-Buttons zeigen beim Überfahren sofort Erklärung, Empfehlung und Live-Status — im Desktop Hub und auf dem Tablet Companion.
4. **Bereinigtes Modulares Game Mode Overlay:** `LAYOUT · LOCKED` / `LAYOUT · EDIT ON`, Cache-Buster in `main.js` und vollständig synchronisierte `tablet-companion/gamemode.html`.
5. **Bewährte R14-Basis erhalten (90/10-Regel):** `LOOK+`-Schutz (`76/76`, `0` Gewehr/Pistole-Leaks), `MOUSE4` 180°-Hold (1-Hop Latch), Sens Scale (`0.5/1.0/1.5★/2.0`/stufenlos) & Zoom Sens (`4:3=0.8123★`, `16:9=1.0`/stufenlos), 3-Bit HUD-FSM, `F1/F2` Vote-Unbind, `F12/ROLLEN` Tablet Live-Sync & `EINFG` Dashboard-Lock.

---

## Repo-Aufbau

| Pfad | Beschreibung |
|:-----|:-------------|
| `cfg/` | 92 CS2 Source-2 Config-Dateien (`valve.rc`, `leeted/`, `core/`, `user/`) |
| `desktop-app/` | Desktop Suite (`main.js`, `renderer/`, `scripts/leeterm-server.js`) |
| `tablet-companion/` | `LEETERM[WEB]™*` Tablet & Phone Companion (`:1337`) |
| `startup/` | PowerShell Boot-/Restore-Skripte & `GameFeeling_Backup_Restore.bat` |
| `skills/` | 11 bereinigte Fach-Skills |
| `docs/` | Präsentationen, Handbücher, Pläne `v008`–`v013`, Walkthroughs & Tasks |
| `STRESS_TEST_R14_CFG.ps1` | Automatisierter CFG-Simulator & Prüfer |
| `VERIFY_REPO_INTEGRITY.py` | Secret-/Privatdatei-/Größen-/Naming-Auditor |

---

## Sicherheit & Datenschutz

Dieses Repository enthält **keine** persönlichen Steam-Session-Dateien (`.vdf`), **keine** Windows-Registry-Dumps (`.reg`), **keine** API-Keys/Tokens und **keine** `node_modules/`.
