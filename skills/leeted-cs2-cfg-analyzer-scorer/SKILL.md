---
name: leeted-cs2-cfg-analyzer-scorer
description: Analysiert beliebige CS2 Source-2 Config-Ordner auf Encoding/BOM, Cbuf-64KB-Sicherheit (<36 KB), Alias-Tiefe (Depth <= 5), Valve cl_allow_multi_input_binds Multi-Action-Konflikte, Runtime-Binds (SDL-Stutter), fehlende //#info-Doku, verwaiste +/- Aliases & Konflikte und berechnet einen 0-100 LEETED™ Pro-Score samt Fix-Report.
---

# LEETED™ CS2 CFG Analyzer & Pro-Scorer (`leeted-cs2-cfg-analyzer-scorer`)

> **Marken-Hoheit:** `LΞΞ7ΞÐ™` (CS2 / Source 2 / Esport) · Eine `DEVKiTZ™` Entwicklung.

## Wann einsetzen?
- Vor und nach jeder Änderung an `cfg/` (Staging, Live oder fremde User-CFG).
- Bei Verdacht auf blockierte Schüsse/Sprünge (`cl_allow_multi_input_binds 0`), SDL-Mikroruckler durch Laufzeit-`bind`s oder Cbuf-Truncation (`> 64 KB`).
- Zur objektiven **0–100 Pro-Score Bewertung** einer fremden oder eigenen Config vor dem Merge ins R14-System-Pack.

## Ausführung

```powershell
python "C:\Users\BAZE²\.gemini\config\skills\leeted-cs2-cfg-analyzer-scorer\scripts\analyze_and_score_cfg.py" "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg" --json
```

## Bewertungsmodell (0–100 Punkte)

| Kategorie | Max | Prüfung |
|:----------|:----|:--------|
| Encoding & Cbuf-Sicherheit | 20 | 0 UTF-8-BOMs, alle Dateien `< 36 KB`, keine Alias-Zeilen `> 295 B` |
| Valve Multi-Input (`cl_allow_multi_input_binds`) | 25 | 0 Tasten-Events (Normal + Schleich-Latch + `EINFG` Refresh) mit >1 `+/-` Gameplay-Action |
| Source-2 Alias-Tiefe (`Depth <= 5`) | 20 | Boot & Tasten-Sweep ohne abgeschnittene `alias`-Kette auf `depth_limit=5` |
| Zero-SDL Input-Stabilität | 15 | 0 Laufzeit-`bind`s innerhalb von Aliases |
| Struktur, Doku & Hygiene | 20 | 100 % `//#info`, 0 verwaiste `+/-` Aliases, 0 `sv_cheats`-ConVars |

## Verbundener Workflow
- Kombiniere mit **`leeted-r14-system-pack-merger`**, um aus dem Score-Report automatisch ein auf den jeweiligen PC abgestimmtes R14-PRO-System-Pack zu bauen.
