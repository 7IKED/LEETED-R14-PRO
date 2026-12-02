# LEETED™ R14 PRO (`1.33.007.77*_testphase-001[ALPHA]`)

> **Aktuelle Testphase:** `1.33.007.77*_testphase-001[ALPHA]` · **Public Release (Januar 2027):** `1.33.007.77*`
> **Offizielles Web Terminal & Taktik-Board:** [`7IKED/LEETERM-WEB-TM`](https://github.com/7IKED/LEETERM-WEB-TM) ([GitHub Pages](https://7iked.github.io/LEETERM-WEB-TM/))
> **Brand Suite (GSI · Demo Parser):** [`7IKED/LEETED-BRAND-SUITE`](https://github.com/7IKED/LEETED-BRAND-SUITE)

---

## Modulare Source 2 Core-Architektur (`cfg/leeted/core/00..09`) · 0.00ms SDL

Alle R14 PRO Bindings nutzen konsequent die router-basierte **0.00ms SDL** Architektur ohne Runtime-Rebinds inside `+`/`-` Aliase und werden durch `STRESS_TEST_R14_CFG.ps1` automatisch geprueft (`22/22` Files, `0` Fehler):

| Taste / Hotkey | Funktion |
|:---------------|:---------|
| `EINFG` (`INS`) | `exec valve.rc` + Keymap offen halten bis Loslassen |
| `POS1` (`HOME`) | `-faceit` echte Namen/Avatare/Farben + Scoreboard + `callvote` |
| `H` / `ALT+H` | Viewmodel (`User -> Proview -> Trillview`) / HUD-Farbe |
| `3` / `4` + Wheel | Non-Damage (`Flash/Smoke/Decoy`) / Damage (`HE/Molo`) + Scroll-Cycle |
| `R` / `MWheelUp` | Lautloses Reload + `+radarzoom` / Reload mit Waffe in Hand |
| `CAPSLOCK` + Wheel / `G` | Einzelne Granaten abwerfen / `CAPS+G` oder `ALT+CAPS` Drop / `G` & `SPACE+G` Graffiti |
| `ALT+B` / `B+SPACE` | Silent Stand-Jump / Duck-Jump / Wheel-Only · Live `SPACE <-> B` Tausch mit Console-Popup |
| `SPACE+SHIFT+CTRL` | Sneak-Toggle einrasten (Reset bei Schuss, SPACE-Release, SHIFT) |
| `T` / `Q+E` / `ALT+Q/E` | Waffenhand + Wechselseite dauerhaft / Sofort-Pistole / Anti-Interrupt |
| `ALT+V` | Nativer CS2 `clutch_mode_toggle` |
| Privacy & Audio | `cl_crosshair_friendly_warning 0`, `cl_show_observer_crosshair 0`, `snd_mute_losefocus false` |

## Desktop Optimizer & GAME MODE (`desktop-app/`)

- **Dropdowns mit Guides:** NVIDIA Reflex (`0 / 1 / 2`) & Spielerkontrast (`0 / 1`) mit Info-Popovers & Registry-Persistenz
- **Quick Tools:** `Discord PiP` (Always-On-Top · minimiert auf `×`), `TeamSpeak 3` (Start/Install), `CS2 Server Picker`
- **`LEETERM[WEB]™*` Auto-Server (`Port 1337`)**
- **`GAME MODE` & `GAME MODE + CS2 (730)`:** Beendet `explorer.exe` + Browser mit dynamischer Autostart-/Steam-/CS2-Whitelist und unclosable Recovery-Overlay (`GAME MODE BEENDEN & EXPLORER STARTEN`).
