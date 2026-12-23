# LΞΞ7ΞÐ™ R14 PRO & DEVKiTZ™ Suite — `v1.33.7.008[beta]`

> **Engine Baseline:** `R14-GOLD-2026-12-12` · **Source 2 Depth:** `<= 5` · **Input:** `0.00ms SDL` · **Stress-Test:** `87/87 PASS` (`0` BOM, `0` fehlende `#info`, `0` Orphan-Plus, `0` Sim-Fehler)  
> **Repo-Startseite / Vollständiges Handbuch:** Siehe [`README.md`](https://github.com/7IKED/LEETED-R14-PRO#readme)

## Neu in `v1.33.7.008[beta]`

### 1. CS2 R14 PRO — Modulare Alt/Neu- & Subfunktions-Engine (`Depth <= 5`, Start = `_1` NEU)
- **`+attax` Kettenbind (`opt_attax_chain_1`):** `#1 +attack` → `crosshair 0` → ATTAX-Prep → `crosshair 1` als letzter Befehl.
- **Post-Shot Crosshair (`opt_postshot_cross_1`):** `CSH8zeBWBNJswKDHBkprsDzuiYrYLqixknA83HG2tS724T` nach `MOUSE1`-Release aktiv bis `SPACE`, `Q` oder `W` (dann Auto-Restore `cm_idle`).
- **`SPACE`-only Move-Sens `0.405` + Crosshair (`opt_space_sens_0405_1` & `opt_sub_space_cross_1`):** `SPACE` Hold = `0.405` + `CSOBVAa3zJrthBE9S3RQCeRrQ7RjoOAoD55HMs9iJUsfLW`, Release = `0.33`.
- **Messer Kombi-Alias (`r14_knife_attax_021`):** `opt_knife_attax_021_1` + Sub-Schalter (`opt_sub_knife_sens_1` `0.21` / `opt_sub_knife_cross_1` ATTAX).
- **Neue Taste `E` Stand-Priorität (`opt_e_flash_decoy_1`):** Hold = `Flash (7) > Smoke (8) > Knife (3)` · Release = `Decoy (9) > Primary (1) > Pistol (2)` (Legacy R14-GOLD über `_0`).
- **Start-Optionen:** `opt_extra_tick_1` (`0 / 1 / 2`) & `opt_ragdolls_kills_1` (`0 / 1`), plus Master-Befehle `opt_preset_v008_new`, `opt_preset_v007_old` und `leeted_opts`.

### 2. Game-Feeling Backup-Tresor & Paralleler Windows Netcode-Sync
- **Fester Vault-Pfad:** `C:\Users\BAZE²\Documents\LEETED_BACKUPS\` mit `startup/GameFeeling_Backup_Restore.bat` (`[1]`..`[9]`: Registry, Netcode, Maus, Game-Feeling, ALLES, 1:1 MouseFix-Generator, `RESTORE_ALL.bat`, CS2 CFG & Suite) + `desktop-app/scripts/LEETED_Backup.ps1` & `/api/backups`.
- **Paralleler Windows Netcode-Sync:** CS2 Tick (`0 / 1 / 2`) synchronisiert parallel TCP/MMCSS (`NetworkThrottlingIndex`, `TcpAckFrequency`, `TcpNoDelay`, `TcpDelAckTicks`); Rate (`LOW..ULTRA`) synchronisiert parallel AFD/TCP Send-/Receive-Windows (`64..512 KB`, MTU `1420`).

### 3. Desktop Suite (`GridStack + offline daisyUI`) & `LEETERM[WEB]™*` (`TuiCss`)
- **Normale Suite (`desktop-app/renderer/`):** 12-Spalten Vanilla `GridStack` + offline `daisyUI`, **44-Zeilen-Telemetrie-Board**, Popup **`CS2 BINDS & SUBFUNKTIONEN`**, **`+ PROFIL ERSTELLEN` + Diff-Guard Modal**, responsives `gamemode.html` Overlay (`1024×768` bis `2560×1440` inkl. `1280×960` 4:3 ohne abgeschnittene Buttons).
- **`LEETERM[WEB]™*` (`TuiCss` :1337):** Separates Release in [`7IKED/LEETERM-WEB-TM`](https://github.com/7IKED/LEETERM-WEB-TM/releases/tag/v1.33.7.008-beta) (ohne GridStack, Duck Search, `/cfg`-Filter, `[ESC]` Drawer).

### 4. Dokumentation & Release-Assets
- `LEETED_R14_PRO_v1.33.7.008-beta_CFG_SUITE.zip` — Komplette R14 PRO `cfg/`, `desktop-app/`, `startup/`, `notes/`, `workflows/`, Audit-/Stress-Test-Skripte, `README.md` & Guide-Integrations-Blaupause.
- `LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.008.pdf` / `_HELL.pdf` / `.html` (9 Seiten, Dunkel & Hell).
- `LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008.pdf` / `_HELL.pdf` / `.html` (8× 16:9 Frames, Dunkel & Hell).

## Verifikation
- `STRESS_TEST_R14_CFG.ps1`: `filesChecked: 87`, `sweepKeys: 166`, `bomFiles: 0`, `oversizedFiles: 0`, `runtimeBinds: 0`, `missingInfo: 0`, `orphanPlus: 0`, `simFailures: 0`, `passed: true`.
- `SECRET_HITS`: `[]` (0 Funde).
