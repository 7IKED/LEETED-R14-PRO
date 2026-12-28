---
name: leeted-game-feeling-backup
description: LEETED™ (LΞΞ7ΞÐ™) Architektur, Runbook und Sicherheitsregeln für Game-Feeling Backup & Restore unter C:\Users\BAZE²\Documents\LEETED_BACKUPS\, GameFeeling_Backup_Restore.bat ([1]..[9]), LEETED_Backup.ps1, 1:1 MouseFix-Generator (SmoothMouseXCurve/YCurve + [0,0,0]), /api/backups sowie strikte Schutzregeln gegen unbeabsichtigten Datenverlust.
---

# LEETED™ Game-Feeling Backup & Restore (`leeted-game-feeling-backup`)

> **Marken-Hoheit:** **`LEETED™` (`LΞΞ7ΞÐ™`)** · *Eine DEVKiTZ™ (DkZ™) Entwicklung.*  
> **Vault-Pfad (Fest verankert):** [LEETED_BACKUPS](file:///C:/Users/BAZE%C2%B2/Documents/LEETED_BACKUPS/)  
> **Primäre Skripte:** [GameFeeling_Backup_Restore.bat](file:///C:/Users/BAZE%C2%B2/Documents/LEETED_BACKUPS/GameFeeling_Backup_Restore.bat) · [LEETED_Backup.ps1](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/scripts/LEETED_Backup.ps1)  
> **Verwandte Skills:** `accidental-data-loss-prevention` · `leeted-system-optimizer` · `leeted-cs2-r14-pro-config`

---

## 1. Sicherheitsregel (`accidental-data-loss-prevention` — EISERNE PFLICHT)

> [!CAUTION]
> **NIEMALS automatisch `reg import`, destruktive Registry-Überschreibungen oder `shutdown /r` ohne ausdrückliche, explizite Zustimmung des Benutzers ausführen!**  
> Automatisierte Agenten dürfen ausschließlich **Backups lesen, anlegen (`backup_fast`, `backup_area`), MouseFix-Dateien generieren (`mousefix`) und `RESTORE_ALL.bat` erzeugen (`gen_restore`)**. Das eigentliche Ausführen von `RESTORE_ALL.bat` (`[8]`) oder ein System-Neustart liegt **immer** in der Hand des Users nach zweifacher Bestätigung (`J` + `RESTORE`).

---

## 2. Architektur des Backup-Vaults (`Documents\LEETED_BACKUPS`)

```text
C:\Users\BAZE²\Documents\LEETED_BACKUPS\
├── GameFeeling_Backup_Restore.bat        # Interaktives BAT-Menü [1]..[9]
├── Snapshots\
│   └── <yyyyMMdd_HHmmss>\
│       ├── Registry\                     # Voll-Hives (HKLM\SYSTEM, SOFTWARE, HARDWARE, HKCU, HKU\.DEFAULT)
│       ├── Mouse\                        # HKCU\Control Panel\Mouse, mouclass, mouhid, Desktop
│       ├── Netcode\                      # Tcpip, Tcpip6, AFD, Multimedia\SystemProfile + netsh + IST-Werte.txt
│       ├── GameFeeling\                  # PriorityControl, Memory Management, Kernel, MMCSS, GraphicsDrivers, powercfg
│       └── CS2_CFG\                      # Live CS2 cfg, Steam 52645\730\local\cfg, SETUP_PROFILES.json, HKCU\Software\LEETED
├── LATEST\                               # Spiegel des jeweils aktuellsten Snapshots ({Registry,Mouse,Netcode,GameFeeling,CS2_CFG})
├── RESTORE\
│   └── RESTORE_ALL.bat                   # Selektives oder vollständiges Restore-Skript (gequotete Pfade + J/RESTORE-Schutz)
└── MouseFix_<Name>\
    ├── Werte.txt                         # Ausgelesene IST-Parameter (Sensitivity, Speed, Thresholds, Kurven)
    ├── Apply_<Name>.bat                  # Einzel-Installer (erst nach User-Freigabe!)
    └── <Name>.reg                        # Exportierte bzw. 1:1 lineare SmoothMouseXCurve/YCurve-Registry
```

---

## 3. Menü- & Bereichsreferenz (`GameFeeling_Backup_Restore.bat` `[1]`..`[9]`)

| Option | Bereich | Gesicherte Registry-Zweige, CLI-Dumps & Dateien |
|:--|:--|:--|
| `[1]` | **Full Registry** | `HKLM\SYSTEM`, `HKLM\SOFTWARE`, `HKLM\HARDWARE`, `HKCU`, `HKU\.DEFAULT` (`.reg` Hive-Exports) |
| `[2]` | **Netcode / TCP-IP** | `Tcpip\Parameters`, `Tcpip6\Parameters`, `AFD\Parameters`, `Multimedia\SystemProfile` + `netsh int tcp show global`, `netsh int tcp show supplemental`, `netsh int ip show global`, `netsh int ipv4 show subinterfaces` -> `IST-Werte.txt` |
| `[3]` | **Mouse** | `HKCU\Control Panel\Mouse`, `Services\mouclass\Parameters`, `Services\mouhid\Parameters`, `HKCU\Control Panel\Desktop` |
| `[4]` | **Game-Feeling** | `PriorityControl`, `Memory Management`, `Session Manager\kernel`, `MMCSS`, `MMCSS\Tasks\Games`, `GraphicsDrivers`, `HKCU\System\GameConfigStore`, `HKCU\Software\Microsoft\GameBar`, `powercfg /getactivescheme` |
| `[5]` | **ALLES sichern** | Führt `[1]` + `[2]` + `[3]` + `[4]` + `[9]` kombiniert in einen gemeinsamen Snapshot aus |
| `[6]` | **Eigenen MouseFix erstellen** | Liest `MouseSensitivity`, `MouseSpeed`, `MouseThreshold1`, `MouseThreshold2`, `SmoothMouseXCurve`, `SmoothMouseYCurve` -> schreibt `Werte.txt`, `Apply_<FIXNAME>.bat` und `<FIXNAME>.reg` |
| `[7]` | **`RESTORE_ALL.bat` generieren** | Erzeugt `RESTORE\RESTORE_ALL.bat` mit korrekt gequoteten Pfaden, Auswahl zwischen selektivem Netcode/Mouse/GameFeeling-Restore oder Full-Hive-Restore inkl. Doppel-Bestätigung (`J` + `RESTORE`) |
| `[8]` | **Restore jetzt ausführen** | Startet `RESTORE\RESTORE_ALL.bat` (nur interaktiv durch User!) |
| `[9]` | **CS2 & LEETED Vault** | Sichert Live CS2 `cfg/`, Steam `userdata\52645\730\local\cfg`, `SETUP_PROFILES.json` und `HKCU\Software\LEETED` |

---

## 4. `LEETED_Backup.ps1` (CLI- & API-Engine)

> **Encoding-Pflicht:** `LEETED_Backup.ps1` ist **UTF-8 MIT BOM (`0xEF 0xBB 0xBF`)** für Windows PowerShell 5.1.

### Aufruf-Signatur & Modi

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\app\scripts\LEETED_Backup.ps1" -Mode <list|backup_fast|backup_area|mousefix|gen_restore|open_dir> [-FixName "LEETED_1to1"] [-Areas "Netcode,Mouse,GameFeeling,CS2_CFG"]
```

| `-Mode` | Funktion | Hinweise |
|:--|:--|:--|
| `list` | Inventarisiert `Documents\LEETED_BACKUPS` | Liefert Snapshot-Anzahl, Größe (MB), `mouseFixes`, `restoreBatExists` |
| `backup_fast` | Schnellsicherung (`Netcode,Mouse,GameFeeling,CS2_CFG`) | Aktualisiert `LATEST\` und erzeugt `RESTORE\RESTORE_ALL.bat`; läuft auch ohne UAC für lesbare Keys |
| `backup_area` | Modulare Sicherung anhand `-Areas` | Unterstützt zusätzlich `Registry` für volle Hives |
| `mousefix` | Erstellt `MouseFix_<FixName>\` | Speichert `Werte.txt`, `Apply_<FixName>.bat`, `<FixName>.reg` |
| `gen_restore` | Baut `RESTORE\RESTORE_ALL.bat` neu | Verwendet `LATEST\` bzw. neuesten Snapshot |
| `open_dir` | Öffnet `Documents\LEETED_BACKUPS` im Explorer | Nur für interaktive UI-Aktionen |

### Erwartete JSON-Ausgabe (Einzeiler)

```json
{"type":"backup_result","ok":true,"baseDir":"C:\\Users\\BAZE²\\Documents\\LEETED_BACKUPS","latestSnapshot":"20261223_154000","snapshotCount":2,"totalSizeMb":18.42,"mouseFixes":["LEETED_Linear_Current"],"restoreBatExists":true,"lastBackupTime":"2026-12-23T15:40:00"}
```

---

## 5. 1:1 Linear MouseFix Referenzwerte (`CPLMouseFix`)

| Parameter / Kurve | Verbindlicher 1:1 Wert |
|:--|:--|
| `MouseSpeed` / `Threshold1` / `Threshold2` | `"0"` / `"0"` / `"0"` (Win32 `SPI_SETMOUSE [0,0,0]`) |
| `MouseSensitivity` | `"10"` |
| `SmoothMouseXCurve` | `00,00,00,00,00,00,00,00,00,A0,00,00,00,00,00,00,00,40,01,00,00,00,00,00,00,80,02,00,00,00,00,00,00,00,05,00,00,00,00,00` |
| `SmoothMouseYCurve` | `00,00,00,00,00,00,00,00,66,A6,02,00,00,00,00,00,CD,4C,05,00,00,00,00,00,A0,99,0A,00,00,00,00,00,38,33,15,00,00,00,00,00` |

---

## 6. Integration mit `/api/backups` (Suite & LEETERM)

1. **Status abfragen:** `GET /api/backups` gibt die Liste aller Snapshots, `latestSnapshot`, `mouseFixes` und `restoreBatExists` zurück.
2. **Aktion auslösen (Loopback-Only):** `POST /api/backups` mit JSON-Body:
   - `{"action":"backup_fast"}`
   - `{"action":"backup_area","areas":"Netcode,Mouse,GameFeeling,CS2_CFG"}`
   - `{"action":"mousefix","fixName":"LEETED_Linear_Current"}`
   - `{"action":"gen_restore"}`
   - `{"action":"open_dir"}`
3. **Verboten über API:** Automatisches `restore` (`reg import`) darf niemals ohne lokale Benutzer-Bestätigung direkt im Terminal erfolgen.
