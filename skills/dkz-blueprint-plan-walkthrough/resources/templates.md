# Vorlagen: Blaupause · Implementierungsplan · Walkthrough

> **Skill:** `dkz-blueprint-plan-walkthrough` (`DEVKiTZ™` Universal Standard)
> **Format:** Markdown + 16:9 Master Extended Edition Hyperframe (`DkZ_LEETED v4.0`)

---

## 1. Marken-Auswahl vor Start

- **CS2 / Gaming / Configs / Esport / LEETERM** → Header: `LΞΞ7ΞÐ™ · Eine DkZ™ Entwicklung.` · Canvas: `DkZBlueprintBg.initAnimatedBg({ brand: 'leeted' })`
- **System / OS / Windows / Workflows / Dev / Universal** → Header: `DEVKiTZ™ · DkZ™ System Architecture` · Canvas: `DkZBlueprintBg.initAnimatedBg({ brand: 'dkz' })`

---

## 2. Markdown Master-Skeleton (3-in-1)

```markdown
# [MARKE] — Blaupause, Implementierungsplan & Walkthrough: <TITEL>

> **Version:** `<vX.Y.Z>` · **Baseline:** `<TAG / COMMIT>` · **Stand:** `<YYYY-MM-DD>`

## Teil 1 — Blaupause (Architektur & 90/10 Prinzip)
- **Zielbild & Scope:** ...
- **4-Säulen / Domain-Architektur:** ...
- **90/10-Abgrenzung:** Was bleibt unberührt (`90%`) vs. gezielte Änderungen (`10%`).
- **Beantwortete Detailfragen:** Q1..Qn mit konkretem Beschluss.

## Teil 2 — Implementierungsplan (`AP-0 .. AP-N`)
| AP | Zielbereich | Konkrete Dateien | Verifikation |
|:---|:------------|:-----------------|:-------------|
| AP-0 | Visual Hyperframe First | `..._HYPERFRAME.html/.pdf` | DOM-Audit + Browser |
| AP-1 | ... | `...` | ... |

## Teil 3 — Walkthrough & QA-Nachweise
- **Ausgeführte Tests & exakte Ergebnisse:** ...
- **Render- / Browser-Kontrolle:** ...
- **Git / Integrität / SHA-256:** ...
```

---

## 3. Hyperframe 16:9 HTML-Gerüst (`DkZ_LEETED v4.0`)

Pflicht-Bausteine für jede 16:9-HTML-Ausgabe:
- `<html lang="de" data-theme="dark">` mit Umschalter `Dunkel | Hell | Matrix` (`T` Shortcut + UI Buttons)
- `<canvas id="leeted-pro-bg"></canvas>` (für `LEETED™`) oder `<canvas id="dkz-sys-bg"></canvas>` (für `DEVKiTZ™`)
- `@media print { #leeted-pro-bg, #dkz-sys-bg, .screen-nav { display: none !important; } }`
- `@page { size: 338.67mm 190.50mm; margin: 0; }`
- Transluzente Slide-Surfaces (`rgba(6,6,8,0.88)` im Dark/Matrix-Modus, `rgba(246,246,247,0.90)` im Hell-Modus), damit der animierte Canvas-Hintergrund sichtbar durchscheint, ohne den Kontrast zu beeinträchtigen.
- **0 System-Emojis** in UI/Chrome/Tags/Buttons, **0 rohe Backticks** in HTML-Texten, **0 Text-Überläufe** (`scrollHeight <= clientHeight`).
