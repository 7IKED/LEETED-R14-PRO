---
name: leeted-guide-tool-integration
description: Schritt-für-Schritt-Skill zur Integration künftiger 3D Map Guides (CSAFAP/Refrag .txt Annotations), externer Hardware-/Audio-/Netzwerk-Tools, Notes-Mirror-Makros und HUD-Overlays in LEETED™ R14 PRO & LEETED Suite über die 5 definierten Plugin-Slots ohne Veränderung von core/*.cfg.
---

# LEETED™ Guide-, Addon- & Tool-Integration (`leeted-guide-tool-integration`)

> **Marken-Hoheit:** **`LEETED™` (`LΞΞ7ΞÐ™`)** · *Eine DEVKiTZ™ (DkZ™) Entwicklung.*  
> **Architektur-Blaupause:** [PLUGIN_AND_GUIDE_INTEGRATION_BLUEPRINT.md](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/docs/PLUGIN_AND_GUIDE_INTEGRATION_BLUEPRINT.md)  
> **Registry-Manifest:** [leeted-integration-manifest.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/leeted-integration-manifest.json)

---

## 1. Goldene 90/10-Integrationsregel

- **`cfg/leeted/core/*.cfg` (`00_kern` bis `09b_keymap`) bleibt UNBERÜHRT (90%).**
- Alle neuen Guides, Addons, Sharecodes, Tool-Karten und Kernel-Hooks werden ausschließlich über die **5 sanktionierten Erweiterungs-Slots (`Slot A`..`Slot E`)** eingehängt (`10%`).
- Jeder neue CS2-Alias muss:
  - ein vorangestelltes `//#info (...)` tragen,
  - `<= 295` Zeichen pro Zeile einhalten,
  - **0** Runtime-`bind`s innerhalb von Aliasen verwenden,
  - eine reale Source-2 Alias-Tiefe **`<= 5`** einhalten,
  - UTF-8 **ohne BOM** gespeichert werden.

---

## 2. Die 5 sanktionierten Erweiterungs-Slots

| Slot | Domäne | Ziel-Pfad / Einstiegspunkt | Sync / API-Vertrag |
|:--|:--|:--|:--|
| **Slot A** | **3D Map & Utility Guides** | `game/csgo/annotations/local/*.txt` + [practice.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/practice.cfg) (`guide_<map>_<side>`) | [SYNC_CSAFAP_3D_GUIDES.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/SYNC_CSAFAP_3D_GUIDES.ps1) + `sv_allow_annotations_access_level 2` |
| **Slot B** | **Modulare CS2 Bind- & Subfunction-Addons** | `cfg/user/addons/*.cfg` -> Hook in [user_options.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_options.cfg) (`opt_addon_*`) | [feature-map.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/feature-map.json) + `POST /api/cfg-options` |
| **Slot C** | **Notes-Mirror & Sharecode-Trigger** | `notes/00_INBOX/*.md` -> `#ch-note`, `#ts3`, `#dc`, `#strat-note` | [SYNC_NOTES_TO_CFG.py](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/notes/SYNC_NOTES_TO_CFG.py) -> `user_notes_mirror.cfg` -> `F2` / `ALT+F2` |
| **Slot D** | **Suite & LEETERM Tool-Karten** | `toolsContainer` + `leeted-integration-manifest.json` | `GET/POST /api/settings`, `/api/profiles`, `/api/backups`, `/api/launch` |
| **Slot E** | **Windows Kernel / Netcode Sync-Hooks** | [LEETED_Engine.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Engine.ps1) + [LEETED_Backup.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Backup.ps1) | Vor jedem Kernel-Hook `backup_fast`-Snapshot erstellen |

---

## 3. Schritt-für-Schritt-Anleitung pro Slot

### 3.1 Slot A: Neuen 3D Map Guide (CSAFAP / Refrag) hinzufügen

1. `.txt`-Annotationsdatei (z. B. `train_CT.txt`) nach `C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\csgo\annotations\local\` kopieren.
2. In [practice.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/practice.cfg) (Sektion 7) einen flachen `//#info`-Alias ergänzen:
   ```cfg
   //#info (guide_train_ct | Laedt 3D Train CT-Side Granaten-Guide)
   alias "guide_train_ct" "annotation_load train_CT"
   ```
3. Sync & SHA-256-Prüfung ausführen:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\SYNC_CSAFAP_3D_GUIDES.ps1" -Json
   ```

### 3.2 Slot B: Modulares CS2 Bind-Addon einhängen

1. Addon-Datei `cfg/user/addons/<addon_name>.cfg` (UTF-8 ohne BOM) anlegen und ausschließlich über `opt_addon_<name>_1` / `_0` Pointer-Aliase umschaltbar machen.
2. `exec user/addons/<addon_name>.cfg` mit `//#info` in `user/user_options.cfg` registrieren.
3. Passenden Eintrag im Array `groups` von [feature-map.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/feature-map.json) ergänzen, sodass der Suite/TUI-Umschalter automatisch Rendern & Persistenz übernimmt.

### 3.3 Slot C: Notes-Mirror Makro & Crosshair-Sharecode anbinden

1. Markdown-Snippet mit `#ch-note`, `@crosshair1..5`, `#ts3`, `#dc` oder `#strat-note` in `notes/00_INBOX/` ablegen.
2. Parser ausführen:
   ```powershell
   python "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\notes\SYNC_NOTES_TO_CFG.py"
   ```
3. In CS2 `ALT+F2` drücken (Live-Reload von `user_notes_mirror.cfg`).

### 3.4 Slot D & E: Externe Tool-Karte & Kernel-Hook registrieren

1. Neuen Tool-Deskriptor in `leeted-integration-manifest.json` (Slot D) eintragen (`id`, `cat`, `name`, `installVia`, `launchAction`, `requiresAdmin`).
2. Falls der Hook Windows-Registry oder Netsettings ändert, einen neuen `-Mode` in `LEETED_Engine.ps1` anlegen (UTF-8 **MIT** BOM!) und vorher `LEETED_Backup.ps1 -Mode backup_fast` triggern.

---

## 4. Abschluss-Gate vor Live-Freigabe

- `STRESS_TEST_R14_CFG.ps1` und `AUDIT_R14_CFG.ps1` melden `0` Fehler.
- `python -m json.tool` bestätigt valide Manifest- und Feature-Map-Dateien.
- Bei `.ps1`-Änderungen bestätigt `Parser::ParseFile` `0` Syntaxfehler und `BOM == True`.
