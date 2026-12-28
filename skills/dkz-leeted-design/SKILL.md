---
name: dkz-leeted-design
description: Offizielles DEVKiTZ™ & LEETED™ Standard-Design-System v4.0 (DkZ_LEETED). Nutze diesen Skill für alle Web-UIs, Dashboards, Electron-Apps, Gadgets und Artefakte im DEVKiTZ/LEETED-Ökosystem: 3 Modi (Dunkel #060608/#fa1e4e, Hell #f6f6f7/#c80a36, Matrix #060608/Neon-Lime #b6ff00), Chamfer-Ecken (--cut 10px, --cut-s 6px), Archivo (125% Display) + JetBrains Mono, 16 Vanilla-Komponenten (window.DkZLeeted), M4A1-S WebAudio-Synthese, Info-Popover ("i"), Guide-Spotlight und Zweisprachigkeit (DE · EN).
---

# DkZ_LEETED™ — Offizielles DEVKiTZ™ Standard-Design System v4.0

> **Marke:** `LEETED™ | Eine DkZ™ Entwicklung.` · **Namespace:** `window.DkZLeeted` (`v1.33.7.77`)
> **Zentrale Dateien:** `C:\DEVKiTZ\01_PROJECTS\01_dashboard\shared\dkz-leeted-design\` (sowie im `resources/`-Ordner dieses Skills).

---

## 1. Drei Modi (`data-theme="dark" | "light" | "matrix"`)

| Modus (`data-theme`) | Fläche (`--bg` / `--surface-1`) | Text (`--fg-1` / `--fg-2`) | Akzent (`--accent` / `--acc-rgb`) | Glow (`--glow`) |
|:---------------------|:--------------------------------|:---------------------------|:----------------------------------|:----------------|
| **`dark` (Standard)** | `#060608` / `#0e0e10` | `#f6f6f7` / `#c9c9d0` | **Neonrot `#fa1e4e`** (`250,30,78`) | `0 0 18px rgba(250,30,78,.5)` |
| **`light`** | `#f6f6f7` / `#ffffff` | `#0e0e10` / `#2c2c35` | **Neonrot `#fa1e4e`** (`--accent-ink: #c80a36`) | `0 0 14px rgba(250,30,78,.3)` |
| **`matrix`** | `#060608` / `#0e0e10` | `#f6f6f7` / `#c9c9d0` | **Neon-Lime `#b6ff00`** (`182,255,0`, Hover `#d4ff4d`) | `0 0 22px rgba(182,255,0,.75), 0 0 4px rgba(230,255,90,.9)` |

- **Wichtig für `matrix`:** Flächen und Schrift bleiben tiefschwarz (`#060608`) und weiß (`#f6f6f7`) wie im Dunkel-Modus. Nur wo `dark` Neonrot zeigt, leuchtet **Neon-Lime (`#b6ff00`)** extrem intensiv.
- **Ampel-Tokens (in allen 3 Modi farbig):**
  - `--ok: #00d084` (`--ok-soft`, `--led-ok`) — Grün ruhig
  - `--warn: #ffb800` (`--warn-soft`, `--led-warn`) — Gelb blinkend (`1.2s`)
  - `--err: #ff3b5c` (`--err-soft`, `--led-err`) — Rot schnell blinkend (`0.8s`)
  - `--info: #55acee` (`--info-soft`) — Blau Info
  - `--pink: #ec4899` — Sekundärfarbe & Emblem-Verlauf

---

## 2. Chamfer-Geometrie, 1px Inset-Ränder, Glas & 3D

- **Chamfer-Ecken (oben links & unten rechts abgeschnitten):**
  - `--cut: polygon(10px 0,100% 0,100% calc(100% - 10px),calc(100% - 10px) 100%,0 100%,0 10px)` (Dialoge, große Karten)
  - `--cut-s: polygon(6px 0,100% 0,100% calc(100% - 6px),calc(100% - 6px) 100%,0 100%,0 6px)` (Knöpfe `.lt-btn`, Kacheln `.lt-tile`, Ringanzeigen `.lt-g`, Toasts `.lt-toast`, Knoten `.lt-node`)
- **Ränder immer als `inset box-shadow`:** `box-shadow: inset 0 0 0 1px var(--border-1)` (bzw. `--border-2`), damit Chamfer-Polygone sauber bleiben.
- **3D-Neigung & Sheen:** `.lt-tile` und `.lt-g` neigen sich beim Hover (`perspective(600px) rotateX(4deg) translateY(-2px)`); `.lt-btn` hat einen diagonalen Sheen-Lichtstreif (`::after`) und 1px Klick-Druck.

---

## 3. Typografie, Sprache & Ikonografie

- **Schriften:** `Archivo` Variable WOFF2 (`font-stretch: 125%` für `.lt-disp`, `112%` für `.lt-btn` / `.lt-tile b`, Versalien per CSS) + `JetBrains Mono` WOFF2 für Etiketten (`.lt-eyebrow` mit `// ` davor) und Code (`.lt-ed`).
- **Sprache:** Deutsch zuerst, Englisch vollständig (`DE · EN` Umschalter oben rechts). Kurze Sätze in Du-Form.
- **Keine Emojis im UI:** Nur offizielle Glyphen verwenden: `→` Weg, `·` Trenner, `✓` erledigt, `×` schließen, `◆` Laufschrift.
- **XSS-Schutz:** Immer `DkZLeeted.esc(str)` vor `innerHTML` verwenden!

---

## 4. Die 16 Komponenten (`resources/bundle.css` & `resources/bundle.js`)

1. **Button (`.lt-btn`, `.lt-btn.pri`, `.lt-btn.ghost`)**
2. **Segment (`.lt-seg`)** — Umschalter für Optionen (`S · M · L`, `Dunkel · Hell · Matrix`, `DE · EN`, Rate, TTL)
3. **Tile (`.lt-tiles.s/.m/.l` + `.lt-tile`)** — Kacheln in 3 Größen (`150px`, `200px`, `280px`) mit `.ic` und `.tx`
4. **Gauge (`.lt-gauges` + `DkZLeeted.gauge({v, max, text, unit, label, color})` + `DkZLeeted.animateGauges()`)**
5. **Ampel (`.lt-led.ok/.warn/.err/.info/.blink` + `.lt-amp.ok/.warn/.err/.info`)**
6. **InfoPopover (`.lt-info > button.lt-i[data-title][data-text][data-ref]` + `DkZLeeted.bindInfo()`)**
7. **GuideSpotlight (`.lt-guide`, `.lt-spot`, `.lt-gcard`)** — Geführte Tour (`// SCHRITT N / M`)
8. **ProposalDialog (`.lt-dlg`, `.lt-dt`)** — Vorschlagsmodus mit Vorher (`.a`) `→` (`.x`) Nachher (`.b`) Tabelle
9. **Toast (`.lt-toast.ok/.err` + `DkZLeeted.toast(host, title, text, kind)`)**
10. **ScriptNode (`.lt-cv`, `.lt-node.in/.logic/.leeted/.out`, `.lt-port.key/.act/.line`, `svg path.lt-wire`)**
11. **EditorLine (`.lt-ed > .ln > .no + .k/.s/.c/.gh + .caret`)**
12. **LangSwitch (`.lt-seg` mit `DE · EN`)**
13. **ThemeSwitch (`.lt-seg` mit `Dunkel · Hell · Matrix`)**
14. **Logo3D (`.lt-logo > .lt-emb + .lt-word` mit `DkZLeeted.logoSVG`)**
15. **Ticker (`.lt-ticker > .tag + .run`)** — `LEETED LIVE` Laufschrift am unteren Rand
16. **Sound (`DkZLeeted.sfx('ok'|'round'|'ask'|'tick'|'err')`)** — Synthetischer M4A1-S Silenced Schuss + Verschluss-Klick
