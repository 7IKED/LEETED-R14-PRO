---
name: dkz-blueprint-plan-walkthrough
description: Universeller DEVKiTZ™ (DkZ™) Master-Skill zur Erstellung kombinierter oder modularer Blaupausen, Implementierungspläne und Walkthroughs (Markdown + interaktive 16:9 Hyperframes + 2-pass PDFs) mit DkZ_LEETED v4.0 Design, Dunkel/Hell/Matrix-Themes, animierten Pro-Gaming- & System-Canvas-Hintergründen sowie strikter Marken-Zuordnung (LEETED™ für CS2/Gaming/Esport, DEVKiTZ™ für System/OS/Workflows/Dashboards).
---

# DEVKiTZ™ Universal Blaupause · Implementierungsplan · Walkthrough (`dkz-blueprint-plan-walkthrough`)

> **Skill-Hoheit:** **`DEVKiTZ™` (`DkZ™`)** — Dieser universelle Struktur- und Dokumentations-Skill gehört zum `DEVKiTZ™`-System-Kern.
> **Verwendungszweck:** Standardisierter Workflow für jede neue Architektur-Blaupause, jeden technischen Implementierungsplan und jeden verifizierten Abschluss-Walkthrough — wahlweise als Markdown-Artefakt-Triade oder als vereintes **16:9 Master Extended Edition Hyperframe** (HTML + Dunkel/Hell-PDF).

---

## 1. Verbindliche Marken-Zuordnung (`LEETED™` vs. `DEVKiTZ™`)

Bei **jedem** erzeugten Dokument, Hyperframe, UI-Overlay oder Skript greift folgende strikte Trennregel:

| Domäne / Kontext | Offizielle Marke & Signatur | Beispiele | Canvas-Hintergrund (`resources/animated_bg_presets.js`) |
|:-----------------|:----------------------------|:----------|:------------------------------------------------------|
| **CS2 / Gaming / Configs / Esport / LEETERM / Pro-UI** | **`LEETED™` · `LΞΞ7ΞÐ™`** (`LΞΞ7ΞÐ™ \| Eine DkZ™ Entwicklung.`) | `cfg/leeted/*`, `taktik.html`, `gamemode.html`, `LEETED_ESPORT_ORG_KIT`, Pro-Gaming Hyperframes, `F2` Notes-Mirror | `initAnimatedBg({ brand: 'leeted' })` — CS2 Radar-Sweep, Sub-Tick-Welle, Fadenkreuz-Vektoren, Aim-Grid |
| **System / OS / Windows / Workflows / Dev / Dieser Skill** | **`DEVKiTZ™` · `DkZ™`** (`DEVKiTZ™`) | Dieser Skill selbst, `01_dashboard`, Windows-System-Scripts, GitHub Hub, BMAD/Ralph-Loop, universelle Architektur-Dokus | `initAnimatedBg({ brand: 'dkz' })` — Modulares Dev-Vektorgitter, Node-Datenfluss, System-Puls |

**Wichtig:** Ein CS2-Artefakt trägt immer das `LΞΞ7ΞÐ™`-Emblem bzw. `LEETED™`-Branding (ggf. mit Sub-Tag `Eine DkZ™ Entwicklung.`); universelle System-, Windows-Infrastruktur- und Meta-Workflow-Artefakte tragen ausschließlich **`DEVKiTZ™` (`DkZ™`)**.

---

## 2. Drei-In-Eins Dokumentationsstandard (90/10 Prinzip)

1. **Teil A — Blaupause (Architektur & Anforderungen):**
   - Problemdefinition, Ist-/Soll-Zustand, 4-Säulen-Struktur oder Domain-DAG.
   - Offene Detailfragen explizit beantworten und mit **einer konkreten Baseline** (Hash/Tag/Version) verankern.
   - 90/10-Regel dokumentieren: *Was bleibt unberührt (`90%`), was wird präzise geändert (`10%`)?*
2. **Teil B — Implementierungsplan (Arbeitspakete `AP-0..AP-N`):**
   - Konkrete Dateipfade, Zielsymbole, Schnittstellen, UI-/HUD-Regeln und Fallback-Verhalten.
   - Explizite Sicherheits- & Handoff-Regeln (Backups vor Destruktivschritten, keine Blind-Commits, Hyperframe bei Visual-First-Requests *vor* Arbeitspaketen öffnen).
3. **Teil C — Walkthrough & QA-Gate (Verifikationsnachweis):**
   - Nur **nachweislich geprüfte** Testergebnisse (Simulatoren, Stress-Tests, Playwright DOM-Audits, Render-Screenshots, SHA-256-Integrität, Git-Commit).
   - Ehrlich abgegrenzte Scope-/Skip-Angaben — niemals Ergebnisse erfinden.

---

## 3. Pflicht-Standard für 16:9 Hyperframes (`DkZ_LEETED v4.0`)

Jede HTML-/PDF-Ausgabe folgt `dkz-leeted-design`:

1. **Drei Live-Themes (`data-theme`):**
   - `dark` (`#060608` / `#0e0e10` / `#fa1e4e`)
   - `light` (`#f6f6f7` / `#ffffff` / `#c80a36` `--accent-ink`)
   - `matrix` (`#060608` / `#0e0e10` / `#b6ff00`)
2. **Typografie & Geometrie:**
   - Display: `Archivo` (`125%`, SemiExpanded, offline als WOFF2 eingebettet) · Code/Telemetrie: `JetBrains Mono`.
   - Chamfer-Ecken `--cut: 10px` / `--cut-s: 6px`.
   - **Keine System-Emojis** im Chrome, in Überschriften oder Statusleisten (`100%` klare Typo/SVG-Icons); keine rohen Markdown-Backticks im sichtbaren HTML.
3. **Animierter `<canvas>`-Hintergrund (NEU Standard):**
   - Verwende `resources/animated_bg_presets.js` im Hintergrund (`position: fixed; inset: 0; z-index: 0; pointer-events: none;`).
   - Slides & Karten liegen leicht transluzent darüber (`backdrop-filter` / alpha-abgestufte Surfaces), sodass die Animation dezent sichtbar bleibt, ohne Lesbarkeit/Kontrast zu schwächen.
   - Respektiert `prefers-reduced-motion: reduce` automatisch und wird via `@media print { #leeted-pro-bg, #dkz-sys-bg { display: none !important; } }` für saubere 16:9-PDF-Drucke (`338.67 x 190.50 mm`) ausgeblendet.
4. **Automatisierte Doppel-Prüfung:**
   - Chromium Playwright Audit für `dark` **und** `light`: `document.fonts.status === 'loaded'`, `overflows === []`, `consoleErrors === []`, `pageErrors === []`, `canvasOk === true`, `chromeHasEmoji === false`, `hasBacktick === false`.
   - Dual-PDF-Export (Dunkel + `_HELL.pdf`) sowie visuelle Kontrolle gerenderter PNG-Frames.

---

## 4. Ausführungs-Checkliste

1. **Domäne klassifizieren:** CS2/Gaming (`LEETED™`) vs. System/OS/Universal (`DEVKiTZ™`) — siehe Abschnitt 1.
2. **Quelle & Vorlagen laden:** Siehe `resources/templates.md` für das vollständige Markdown- & Hyperframe-Gerüst.
3. **Animiertes Canvas einbetten:** Passendes Preset aus `resources/animated_bg_presets.js` (`'leeted'` oder `'dkz'`).
4. **Build & Audit ausführen:** HTML + Dunkel-PDF + Hell-PDF erzeugen, Chromium-Audit + Bildprüfung durchlaufen.
5. **Ablage & Sync:** Zielprojekt + Staging + Changelog/Walkthrough synchronisieren und Commit-Referenz vermerken.
