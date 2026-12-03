# LΞΞ7ΞÐ™ R14 PRO (`1.33.007.77*_testphase-001[ALPHA]`)

> **Aktuelle Testphase:** `1.33.007.77*_testphase-001[ALPHA]` · **Public Release (Januar 2027):** `1.33.007.77*`
> **Offizielles Web Terminal & Taktik-Board:** [`7IKED/LEETERM-WEB-TM`](https://github.com/7IKED/LEETERM-WEB-TM) ([GitHub Pages](https://7iked.github.io/LEETERM-WEB-TM/))
> **Brand Suite (GSI · Demo Parser):** [`7IKED/LEETED-BRAND-SUITE`](https://github.com/7IKED/LEETED-BRAND-SUITE)

---

## Modulare Source 2 Core-Architektur (`cfg/valve.rc` -> `cfg/leeted/core/00..09`) · 0.00ms SDL

Alle **85 `LΞΞ7ΞÐ™` R14 PRO `.cfg`/`.rc`-Dateien** sind **UTF-8 ohne BOM** (`0` `Unknown command ''!`), strikt **unter 39 KB je Datei** (`R14_STATE_1/2.cfg` & `infoconsole_1..6.cfg` gegen Source-2 64 KB `Cbuf` Overflow), zu **100 % mit `//#info (...)` dokumentiert** und durch `STRESS_TEST_R14_CFG.ps1` (`85/85` Dateien, `158` Tasten-Sweep, `0` Fehler) sowie `ANALYZE_CS2_LOG.ps1` validiert:

| Taste / Hotkey | Funktion |
|:---------------|:---------|
| `Q` / `Q + MWheelUp` | **Nur `Q`** = Pistole (`slot2;hand>`), Loslassen = `best_weapon` · **`Q + MWheelUp`** = Pistole bleibt dauerhaft |
| `SPACE + Q` / `SPACE + Q + E` | **Nur `SPACE + Q`** = Messer (`<hand;slot3;look1`) · **`SPACE + Q + E`** = Pistole dauerhaft eingerastet |
| `E` (`+use_buy`) | Mit **`W` oder Schleichen (`SHIFT`/Latch)** = **nur Türen/Interaktion (`+use`)** · Im Stand = Kaufmenü-Hold (`buymenu` -> `buy_close`) |
| `N` (`scancode17`) | Wechselt **Duckjump <-> Silent Jump** · Drücken = Konsole AUF + Status · Loslassen = Konsole ZU (`1-Action-pro-Event`) |
| `B` / `B halten + SPACE` | `B` = Sprung + Kaufmenü-Hold · **`B` halten + `SPACE`** tauscht live alle Rollen von `B` und `SPACE` (+ Konsolen-Popup) |
| `SPACE + 2x SHIFT` | Historischer **Doppelklick-Sneak-Latch** während `SPACE` (Dauer-Schleichen bis nächster `SHIFT`-Druck; `1x SHIFT` resettet) |
| `SPACE + W + MWheelUp` | Zieht sofort Messer (`<hand;slot3;look1` · `TEAMKRAFT tknife` Erbe) · `MWheelUp` allein = `+reload` (Waffe bleibt) |
| `ALT` (`+cmalt`) | Aktiviert `cl_buywheel_donate_key 1` + `donate_on` (Numpad Auto-Drop) + `buymenu` beim Halten, schließt beim Loslassen |
| `EINFG` (`INS`) | Halten = Konsole AUF mit `LΞΞ7ΞÐ™` ASCII-Keymap (kein Re-Bind!) · Loslassen = Konsole ZU + `<8ms` `R14_REFRESH.cfg` |
| `POS1` (`HOME`) | `-faceit` echte Spielernamen, Spielerfotos & Farbenrand + Scoreboard + `callvote` |
| `H` / `ALT + H` / `T` | `H` = Viewmodel (`User -> Proview -> Trillview`) · `ALT+H` = HUD-Farbe · `T` / `ALT+K` = Waffenhand Rechts <-> Links |
| `3` / `4` + Wheel · `R` | `3` = Non-Damage (`Flash/Smoke/Decoy`) · `4` = Damage (`HE/Molo`) + Wheel-Cycle · `R` = Silent-Reload + `+radarzoom` |
| `CAPSLOCK` + Wheel / `G` | `CAPS + MWheelUp` wirft einzelne Granaten ab · `G` = Graffiti-Menü · `SPACE + G` = Fast-Graffiti |
| Privacy & Audio | `cl_crosshair_friendly_warning 0`, `cl_show_observer_crosshair 0`, `snd_mute_losefocus false` |

---

## Desktop Optimizer, Runtime `.log` Auditor & GAME MODE (`desktop-app/`)

- **Runtime `.log` & Unknown-Bind Prüfer:** `STRESS_TEST_R14_CFG.ps1` (Alias State-Machine Simulator) & `ANALYZE_CS2_LOG.ps1` (`-condebug` `console.log` Scanner)
- **Dropdowns mit Guides:** NVIDIA Reflex (`0 / 1 / 2`) & Spielerkontrast (`0 / 1`) + `LΞΞ7ΞÐ™` Video-Preset mit Registry-Persistenz
- **Quick Tools:** `Discord PiP`, `TeamSpeak 3`, `CS2 Server Picker`, **`LEETERM[WEB]™*` (`Port 1337`)**, `GAME MODE`
