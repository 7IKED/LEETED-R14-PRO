# LEETED™ R14 PRO — Integrations-Blaupause für künftige 3D-Guides, Addons & Tools

> **Marken-Zuordnung:** **`LEETED™` (`LΞΞ7ΞÐ™`)** *(CS2 Config, 3D Guides, Addons & Pro-UI)* · *Orchestriert durch **`DEVKiTZ™` (`DkZ™`)***  
> **Release-Kontext:** `v1.33.7.008[beta]` auf Engine-Baseline `R14-GOLD-2026-12-12`  
> **Maschinenlesbares Manifest:** [leeted-integration-manifest.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/leeted-integration-manifest.json)  
> **Zugehöriger Skill & Workflow:** [leeted-guide-tool-integration](file:///C:/Users/BAZE%C2%B2/.gemini/config/skills/leeted-guide-tool-integration/SKILL.md) · [leeted-guide-integration.md](file:///C:/DEVKiTZ/.agents/workflows/leeted-guide-integration.md)

---

## 1. Teil A — Architektur-Blaupause (90/10 Erweiterungsprinzip)

Das `LEETED™ R14 PRO`-Ökosystem folgt strikt der **90/10-Regel**:
- **90% geschützter Engine-Kern:** `cfg/leeted/core/00_kern.cfg` bis `09b_keymap.cfg`, `R14_SENS_RULES.cfg` und `CROSS_MENU.cfg` bleiben bei künftigen Guide-, Makro-, Hardware- oder Tool-Erweiterungen **unberührt**.
- **10% sanktionierte Erweiterungs-Slots (`Slot A`..`Slot E`):** Jede neue Funktion dockt ausschließlich über genau einen der 5 definierten Slots an. Dadurch bleiben Source-2 Alias-Tiefe (`Depth <= 5`), `//#info`-Abdeckung (`100%`), `runtimeBinds = 0`, UTF-8-Encoding-Regeln und Windows-Backup-Schutz dauerhaft garantiert.

### 1.1 Gesamtarchitektur der 5 Plugin-Slots

```mermaid
flowchart TD
    CORE["LEETED R14 PRO Kern (90% geschuetzt: core/*.cfg & R14_SENS_RULES.cfg)"]

    SLOTA["Slot A: 3D Map & Utility Guides (annotations/local/*.txt -> practice.cfg)"]
    SLOTB["Slot B: Modulare CS2 Addons (cfg/user/addons/*.cfg -> user_options.cfg)"]
    SLOTC["Slot C: Notes-Mirror & Sharecodes (notes/00_INBOX/*.md -> F2 / ALT+F2)"]
    SLOTD["Slot D: Suite & LEETERM Tool-Karten (toolsContainer + /api/*)"]
    SLOTE["Slot E: Windows Kernel & Netcode Hooks (LEETED_Engine.ps1 + LEETED_Backup.ps1)"]

    GATE["QA-Gate: STRESS_TEST_R14_CFG + AUDIT_R14_CFG + Depth-5 + PS5.1 BOM + Playwright"]
    VAULT["Backup-Vault: Documents/LEETED_BACKUPS (Snapshots + LATEST + RESTORE_ALL.bat)"]

    SLOTA -->|"SYNC_CSAFAP_3D_GUIDES.ps1"| CORE
    SLOTB -->|"Pointer opt_addon_* / feature-map.json"| CORE
    SLOTC -->|"SYNC_NOTES_TO_CFG.py"| CORE
    SLOTD -->|"GET/POST /api/cfg-options & /api/settings"| SLOTB
    SLOTD -->|"GET/POST /api/backups & /api/launch"| SLOTE
    SLOTE -->|"Pre-Change backup_fast"| VAULT

    SLOTA --> GATE
    SLOTB --> GATE
    SLOTC --> GATE
    SLOTD --> GATE
    SLOTE --> GATE
```

---

## 2. Extension-Points Übersicht (`Slot A` bis `Slot E`)

| Slot | Kategorie | Primärer Ablageort | Einstiegspunkt / Trigger | Sync / API-Schnittstelle | Pflicht-Prüfung |
|:--|:--|:--|:--|:--|:--|
| **Slot A** | **3D Map & Utility Guides** | `annotations/local/*.txt` | `practice.cfg` (`guide_<map>_<side>`) | [SYNC_CSAFAP_3D_GUIDES.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/SYNC_CSAFAP_3D_GUIDES.ps1) | `sv_allow_annotations_access_level 2`, SHA-256 Sync |
| **Slot B** | **Modulare CS2 Bind- & Subfunktions-Addons** | `cfg/user/addons/*.cfg` | `opt_addon_*` in [user_options.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_options.cfg) | [feature-map.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/feature-map.json) + `POST /api/cfg-options` | `Depth <= 5`, `missingInfo = 0`, `runtimeBinds = 0` |
| **Slot C** | **Notes-Mirror & Sharecode-Trigger** | `notes/00_INBOX/*.md` | `F2` (`scancode59`) / `ALT+F2` | [SYNC_NOTES_TO_CFG.py](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/notes/SYNC_NOTES_TO_CFG.py) -> `user_notes_mirror.cfg` | Zeile `<= 295` Zeichen, Base-57 Decoder, Cheat-Filter |
| **Slot D** | **Suite & LEETERM Tool-Karten** | `toolsContainer` + Manifest | Klick auf Tool-Kachel in Suite / TUI | `GET/POST /api/settings`, `/api/profiles`, `/api/backups`, `/api/launch` | `esc()` vor `innerHTML`, 3 Themes, `0` Console-Errors |
| **Slot E** | **Windows Kernel- / Netcode-Sync-Hooks** | [LEETED_Engine.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Engine.ps1) | `-Mode <hook>` / `tick_ragdoll_set` | [LEETED_Backup.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Backup.ps1) (`backup_fast` vor Änderung) | UTF-8 **MIT** BOM, `Parser::ParseFile = 0`, kein Auto-Restore |

---

## 3. Teil B — Spezifikation & Verträge der 5 Slots

### 3.1 Slot A — 3D Map & Utility Guides (CSAFAP / Refrag)

- **Quelle:** `C:\Program Files (x86)\Steam\userdata\52645\730\local\cfg\csgo\annotations\local\*.txt`
- **Ziel im Spiel:** `...\Counter-Strike Global Offensive\game\csgo\annotations\local\*.txt` + `resource\platform_english.txt`
- **Voraussetzung:** `sv_allow_annotations_access_level 2` muss in `cfg/leeted/practice.cfg` gesetzt bleiben.
- **Alias-Template in `practice.cfg`:**

```cfg
//#info (guide_train_ct | Laedt 3D Train CT-Side Granaten-Guide)
alias "guide_train_ct" "annotation_load train_CT"
//#info (guide_off | Blendet geladene 3D-Annotation-Guides aus)
alias "guide_off" "annotation_clear"
```

- **Sync-Befehl:**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\SYNC_CSAFAP_3D_GUIDES.ps1" -Json
```

---

### 3.2 Slot B — Modulare CS2 Bind- & Subfunktions-Addons (`cfg/user/addons/*.cfg`)

Neue Gameplay- oder HUD-Makros werden niemals direkt in `core/*.cfg` geschrieben, sondern als gekapselte Pointer-Addons unter `cfg/user/addons/<addon>.cfg` angelegt und über `user_options.cfg` + `feature-map.json` schaltbar gemacht.

#### CS2 Alias-Hook-Template (100% R14-konform)

```cfg
// =============================================================================
// LΞΞ7ΞÐ™ R14 ADDON — <ADDON_NAME> (cfg/user/addons/<addon>.cfg)
// =============================================================================
//#info (addon_<name>_on / off | Pointer-Wechsel ohne Runtime-Bind, Depth <= 5)
alias "r14_addon_<name>_run" "echo >>> [ADDON <NAME> AKTIV] <<<"
//#info (alias | Pointer auf aktive Logik)
alias "r14_addon_<name>_ptr" "r14_addon_<name>_run"
//#info (opt_addon_<name>_1 | NEU: Addon aktiv)
alias "opt_addon_<name>_1" "alias r14_addon_<name>_ptr r14_addon_<name>_run"
//#info (opt_addon_<name>_0 | ALT: Addon deaktiviert [noop])
alias "opt_addon_<name>_0" "alias r14_addon_<name>_ptr noop"
//#info (opt_sub_<name>_sound_1 | Subfunktion: Audio-Feedback AN)
alias "opt_sub_<name>_sound_1" "alias r14_addon_<name>_sfx play sounds/ui/beepclear"
//#info (opt_sub_<name>_sound_0 | Subfunktion: Audio-Feedback AUS)
alias "opt_sub_<name>_sound_0" "alias r14_addon_<name>_sfx noop"
```

#### JSON-Vertrag für `app/renderer/feature-map.json`

```json
{
  "id": "addon_<name>",
  "titleDe": "Mein Modulares Addon",
  "titleEn": "My Modular Addon",
  "optPrefix": "opt_addon_<name>",
  "values": ["0", "1"],
  "defaultVal": "1",
  "descDe": "Schaltet das Addon ueber Pointer-Aliase ohne Runtime-Binds ein oder aus.",
  "subfunctions": [
    {
      "id": "sub_<name>_sound",
      "titleDe": "Audio-Feedback beim Ausloesen",
      "optPrefix": "opt_sub_<name>_sound",
      "values": ["0", "1"],
      "defaultVal": "1"
    }
  ]
}
```

#### API-Vertrag (`/api/cfg-options`)

- `GET /api/cfg-options` liefert das Schema aus `feature-map.json` inklusive der live aus `user_options.cfg` gelesenen Werte.
- `POST /api/cfg-options` akzeptiert `{"updates": {"opt_addon_<name>": 1, "opt_sub_<name>_sound": 1}}`, schreibt `user_options.cfg` UTF-8 ohne BOM und ermöglicht den sofortigen Ingame-Reload via `[EINFG]`.

---

### 3.3 Slot C — Notes-Mirror & Sharecode-Trigger (`F2` / `ALT+F2`)

Der Python-Compiler [SYNC_NOTES_TO_CFG.py](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/notes/SYNC_NOTES_TO_CFG.py) liest `notes/01_AKTIV/P-LEETED-GAMER-NOTES.md` sowie beliebige Drop-Ins in `notes/00_INBOX/*.md` und erzeugt automatisch R14-konforme `user_notes_mirror.cfg`-Einträge.

| Tag in Markdown | Ziel-Bind / Alias | Funktion |
|:--|:--|:--|
| `#ch-note` / `@crosshair1..5` | `user_ch1`..`user_ch5` | Dekodiert sowohl Legacy `CSGO-...` (18B Base-57) als auch CS2 `CS...` (46-Zeichen `cs2-v1`) sicher ohne Cheat-ConVars |
| `#ts3` | `r14_f2_ts3` | TeamSpeak-IP / Connect-Hinweis im `F2`-Overlay |
| `#dc` | `r14_f2_dc` | Discord-Call / Invite-Notiz im `F2`-Overlay |
| `#strat-note` | `r14_f2_strat` | Runden-/Taktik-Hinweis im `F2`-Overlay (gefiltert & auf `<= 295` Zeichen begrenzt) |

---

### 3.4 Slot D — Suite & LEETERM Tool-Karten (`toolsContainer` + API)

Externe Audio-, Netzwerk-, Hardware- oder Overlay-Tools werden als standardisierte Deskriptoren in [leeted-integration-manifest.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/leeted-integration-manifest.json) gepflegt und über `toolsContainer` in der Suite sowie die API-Endpunkte gesteuert:

```json
{
  "id": "custom_audio_eq",
  "slot": "D",
  "cat": "AUDIO",
  "name": "Equalizer APO / Footstep Tuning",
  "nameEn": "Equalizer APO / Footstep Tuning",
  "desc": "Startet oder installiert das Audio-Routing-Profil fuer CS2.",
  "descEn": "Launches or installs the CS2 audio routing profile.",
  "installVia": "winget",
  "launchAction": "custom_audio_eq",
  "requiresAdmin": true
}
```

#### Verbindliche API-Endpunkte (`leeterm-server.js` `:1337`)

| Endpunkt | Methode | Zweck |
|:--|:--|:--|
| `/api/settings` | `POST` | Live-Rate, `GameModeRatePreset`, `targetFreq`, `videoPreset`, `reflexMode`, `playerContrast`, `extraTick`, `killRagdolls` |
| `/api/profiles` | `GET` / `POST` | `SETUP_PROFILES.json` laden, Profil speichern (`save`), aktivieren (`apply`) oder löschen (`delete`) — geschützt durch Diff-Guard |
| `/api/backups` | `GET` / `POST` | Vault-Status in `Documents\LEETED_BACKUPS` lesen; `backup_fast`, `backup_area`, `mousefix`, `gen_restore`, `open_dir` auslösen |
| `/api/cfg-options` | `GET` / `POST` | `feature-map.json` + `user_options.cfg` synchronisieren |
| `/api/launch` | `POST` | Tool-Karten starten (`teamspeak`, `server_picker`, `npi_open`, `npi_apply`, `discord_pip`, `cs2_clean`) |

---

### 3.5 Slot E — Windows Kernel- / Netcode-Sync-Hooks (`LEETED_Engine.ps1` + Backup)

Jede System-, Registry-, MTU-, AFD- oder Timer-Erweiterung wird als gekapselter `-Mode` in `LEETED_Engine.ps1` implementiert und befolgt 4 Sicherheitsregeln:
1. **Pre-Change Snapshot:** Vor Schreibzugriffen auf `HKLM` / `netsh` immer `LEETED_Backup.ps1 -Mode backup_fast` ausführen.
2. **Non-Admin Graceful Fallback:** `HKLM`-Schreibzugriffe in `try/catch` kapseln und `elevatedApplied: true/false` sauber im JSON melden, während `HKCU:\Software\LEETED` stets persistiert wird.
3. **PowerShell 5.1 BOM-Pflicht:** `LEETED_Engine.ps1`, `LEETED_Backup.ps1` und `dkz-cs2-pro-restore.ps1` ausschließlich als **UTF-8 MIT BOM (`0xEF 0xBB 0xBF`)** speichern.
4. **Verbot automatischer Restores:** `reg import`, `RESTORE_ALL.bat` oder `shutdown /r` dürfen niemals automatisiert ohne explizite Benutzerfreigabe laufen.

---

## 4. Teil C — Onboarding-Checkliste & QA-Gate für neue Erweiterungen

- [ ] **Slot-Prüfung:** Erweiterung nutzt ausschließlich Slot A, B, C, D oder E; `cfg/leeted/core/*.cfg` ist `0` Bytes verändert.
- [ ] **CFG-Integrität:** Alle neuen `.cfg`-Dateien sind UTF-8 **ohne BOM**, jede ausführbare Zeile hat `//#info (...)`, Zeilenlänge `<= 295`, `runtimeBinds == 0`, `Depth <= 5`.
- [ ] **Manifest & Schema:** `python -m json.tool` auf `feature-map.json` und `leeted-integration-manifest.json` meldet Exit-Code `0`.
- [ ] **PowerShell-Sicherheit:** Geänderte `.ps1`-Dateien haben UTF-8 **MIT BOM** und `0` Errors in `[System.Management.Automation.Language.Parser]::ParseFile`.
- [ ] **UI-Konformität:** Suite & LEETERM rendern ohne CDN, ohne `console.log`, mit `esc()` vor `innerHTML`, in allen 3 Themes (`dark`, `light`, `matrix`) und mit `scrollWidth <= innerWidth` bei `1280x960` sowie `1920x1080`.
- [ ] **Backup-Nachweis:** Aktueller Snapshot existiert in `C:\Users\BAZE²\Documents\LEETED_BACKUPS\LATEST\` samt aktualisierter `RESTORE\RESTORE_ALL.bat`.
- [ ] **Automatisierter Lauf:** `STRESS_TEST_R14_CFG.ps1`, `AUDIT_R14_CFG.ps1` und `leeted_v008_audit_workflow.py` bestanden.
