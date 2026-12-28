---
name: dkz-leeted-release-pipeline
description: DEVKiTZ™ (DkZ™) x LEETED™ 90/10 Release-, Swarm-Orchestrierungs- und Verifikations-Pipeline für Swarm Neon/Hydro Fan-Out, Staging -> Live -> Suite -> Dokumente\ltdd Mirror-Sync, Dual Dark/Light 16:9 Hyperframe-PDF-Builds, SHA256_MANIFEST.json Integritätsprüfung und saubere Git-Commits.
---

# DEVKiTZ™ × LEETED™ Release- & Verifikations-Pipeline (`dkz-leeted-release-pipeline`)

> **Marken-Hoheit:** **`DEVKiTZ™` (`DkZ™`)** *(System-Orchestrierung & Release-Pipeline)* für **`LEETED™` (`LΞΞ7ΞÐ™`)**  
> **Orchestrierungs-Skript:** [leeted_v008_audit_workflow.py](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/workflows/leeted_v008_audit_workflow.py)  
> **Deployment-Swap:** [APPLY_R14_SWAP.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/APPLY_R14_SWAP.ps1)  
> **Offline Master-Vault:** [ltdd](file:///C:/Users/BAZE%C2%B2/Documents/ltdd/)

---

## 1. 90/10 Swarm Fan-Out Architektur (`Neon` / `Hydro`)

Jede Release-Iteration trennt strikt zwischen **90% geschützter Baseline (`R14-GOLD-2026-12-12`)** und **10% gezieltem Feature-Delta**, verteilt auf isolierte Dateieigentümer im Swarm:

| Agent-Typ | Domäne | Beispiel-Auftrag |
|:--|:--|:--|
| **`cfg-neon`** | CS2 R14 CFG Engine | `CROSS_MENU.cfg`, `R14_SENS_RULES.cfg`, `core/*.cfg`, `user_options.cfg`, `feature-map.json` + Depth-5 Simulator |
| **`backup-hydro`** | Backup-Vault & Kernel/Netcode PS1 | `Documents\LEETED_BACKUPS`, `LEETED_Backup.ps1`, `LEETED_Engine.ps1`, `dkz-cs2-pro-restore.ps1` |
| **`suite-neon`** | Desktop Suite & GameMode Overlay | Modulares 12-Spalten Layout-Gerüst, `vendor/daisyui/*`, `dkz-feature-toggles.js`, `index.html`, `gamemode.html` + Playwright |
| **`leeterm-hydro`** | Web Terminal (TuiCss) | `LEETERM_WEB_TM/vendor/tuicss/*`, `LEETERM_WEB_TM/index.html`, `gamemode.html` + Playwright |
| **`skills-hydro`** | Skills, Workflows, Audit & Blueprint | 4 `SKILL.md` + Mirrors, 4 Workflows, `leeted_v008_audit_workflow.py`, Integrations-Blaupause + Manifest |

---

## 2. Vier-Stufen-Sync (`Staging -> Live -> Suite -> Dokumente\ltdd`)

### Stufe 1 — Staging QA-Gate (vor jedem Copy!)

1. **CFG Audit:** `STRESS_TEST_R14_CFG.ps1` (`passed: true`, `simFailures: 0`, `bomFiles: 0`, `runtimeBinds: 0`, `missingInfo: 0`) & `AUDIT_R14_CFG.ps1` (`orphanPlus: 0`, `overrides: 0`).
2. **Depth-5 Verification:** Python Source-2 Simulator (`depth_limit = 5`) auf allen neuen + alten Chains (`opt_preset_v008_new` & `opt_preset_v007_old`).
3. **PowerShell 5.1 Gate:** Alle `.ps1` besitzen UTF-8 **MIT BOM (`0xEF 0xBB 0xBF`)** und `0` Parser-Errors.
4. **UI Playwright Gate:** Headless Chromium Prüfung auf `1280x960` (4:3) und `1920x1080` (`scrollWidth <= innerWidth`, `consoleErrors: []`, `pageErrors: []`).

### Stufe 2 — Staging -> Live & Suite Swap

- Ausführen von `APPLY_R14_SWAP.ps1` (erzeugt zuerst automatisch Archiv-Snapshot unter `C:\DEVKiTZ\99_ARCHIVE\cs2_cfg_backup_before_R14_<timestamp>`).
- Synchronisiert:
  - Live CS2 `game\csgo\cfg` (`valve.rc`, `leeted/*.cfg`, `leeted/core/*.cfg`, `user/*.cfg`)
  - Projekt-Mirror `C:\DEVKiTZ\01_PROJECTS\LEETED_R12_PRO_CFG`
  - Suite-Ziele (`leeted-setup-v1.33.7.77`, `leeted-setup-v1.33.7.77-repo`, Desktop `LEETED_Setup_v1.33.7.77\resources\app`)
  - `C:\DEVKiTZ\04_SYSTEM\startup\dkz-cs2-pro-restore.ps1` & `dkz-cs2-clean-start.ps1`
  - `LEETERM_WEB_TM` (TuiCss-Webroot & `leeterm-server.js`)

### Stufe 3 — Dual Dark/Light 16:9 Hyperframe PDF Build

Nach `dkz-blueprint-plan-walkthrough` (`DkZ_LEETED v4.0`):
- **Dunkel-PDF (`#060608` / `#fa1e4e`):** `<NAME>.pdf` (`338.67 x 190.50 mm`, `printBackground: true`, `preferCSSPageSize: true`)
- **Hell-PDF (`#f6f6f7` / `#c80a36`):** `<NAME>_HELL.pdf` (mit erzwungenem `data-theme="light"` vor PDF-Print)
- **Pflicht-Checks:** `document.fonts.status === 'loaded'`, `overflows === []`, `chromeHasEmoji === false`, `hasBacktick === false`.

### Stufe 4 — `Dokumente\ltdd` Mirror & `SHA256_MANIFEST.json`

1. Aktualisierte Stände nach `C:\Users\BAZE²\Documents\ltdd\` spiegeln (`01_LIVE_CS2_CFG`, `02_CS2_3D_ANNOTATIONS_AND_RESOURCE`, `04_LEETED_WINDOWS_SUITE_AND_STAGING`, `05_HYPERFRAMES_GRAPH_AND_DOCS`, `06_SIDE_INFO_SKILLS_AND_METADATA`).
2. Vorherigen Live-Stand als zeitgestempelten Ordner `_BACKUP_vor_<release>_<yyyyMMdd_HHmmss>` sichern (niemals löschen!).
3. `07_INTEGRITY\SHA256_MANIFEST.json` und `07_INTEGRITY\SHA256_CHECKSUMS.txt` über alle Dateien im `ltdd`-Vault neu berechnen und verifizieren.

---

## 3. Git-Commit & Handoff-Standard

```bash
git status --short
git add <explizite-gepruefte-dateipfade>
git commit -m "feat(leeted-r14): release v1.33.7.008[beta] verified"
```

- **Keine blinden `git add -A`-Commits** über unbeteiligte Artefakte oder Secrets.
- Commit-Message konventionell (`feat(...)` / `docs(...)` / `fix(...)`) mit exaktem Verifikations-Stand.
