# LEETED™ R14 PRO — ENGINE BASELINE `R14-GOLD-2026-12-12` (`v1.33.7.008[beta]`)

> **Status:** Verifizierter Referenz-Stand (`R14-GOLD-2026-12-12` · Ausbaustufe **`v1.33.7.008[beta]`** mit modularen Alt/Neu- & Subfunktions-Schaltern)  
> **Stand:** 2026-12-23 · **Scope:** Live CS2 `cfg/`, Staging (`01_PROJECTS/LEETED_R14_STAGING/cfg/`), Offline-Suite (`Dokumente\ltdd\`), Backup-Tresor (`Dokumente\LEETED_BACKUPS\`)  
> **Git-Anker:** Branch `feat/goal-universal-project-recovery-v2` · Annotiertes Tag `leeted-r14-engine-gold-2026-12-12` (`f81bc4bc`)

---

## 1. Verbindliche 10 Engine-Garantien & `v1.33.7.008[beta]` Alt/Neu-Erweiterung

| # | Bereich | Verbindliches Engine-Verhalten (`_1` = NEU-Startstandard · `_0` = `v1.33.7.007` Gold-Fallback) | Primäre Anker-Datei(en) |
|:--|:--------|:--------------------------------|:------------------------|
| 1 | **Sens State-Machine & Messer-Modus** | `SPACE` Down = **`0.405`** (`opt_space_sens_0405_1`, Alt `_0` = `0.41`) + Move-Crosshair `CSOBVA...` (`opt_sub_space_cross_1`), strikt abhängig von `SPACE`; `SPACE` Up = `0.33` (außer aktiver Fire-State); Messer ohne `SPACE` = **`0.21` + ATTAX** (`r14_knife_attax_021`, `opt_knife_attax_021_1`); `MOUSE1` = `0.205` sticky bis `SPACE`, `Q` oder `W`; `Q` Down resettet nur `0.205 -> 0.33` (`noop` bei `SPACE`); `W` Down (`+r14_w_fwd`) -> `0.33`; `ALT+N` 5/5 erhält FSM (**Tiefe <= 5**). | `leeted/R14_SENS_RULES.cfg`, `leeted/core/01_sens_j.cfg`, `leeted/core/02_move-jmp_b.cfg` |
| 2 | **`E` im Stand vs. Bewegung** | **NEU (`opt_e_flash_decoy_1`):** Hold = `<hand;slot3;slot8;slot7` (**`Flash > Smoke > Messer`**); Release = `<hand;slot3;hand>;slot2;slot1;slot9` (**`Decoy > Hauptwaffe > Pistole`**). **ALT (`_0`):** `C4 > Decoy > Flash > Messer` -> `Smoke`. Mit `W` / `SHIFT` / Sneak-Latch = `+use` Tür-only. | `leeted/core/03_weap_qe.cfg`, `leeted/R14_SENS_RULES.cfg` |
| 3 | **`Q`, `Q+E`, `Q+SPACE` & `SPACE`-Release** | `SPACE` Down alleine = kein Waffenwechsel; `SPACE` Up alleine = `best_weapon` (`slot1`) außer nach `MWheelUp`/`MOUSE1`; `Q` alleine = `slot2`, Up = `slot1`; `Q+E` = Pistole <-> Messer (`0.21 + ATTAX`); `Q+SPACE` / `SPACE+Q` = `slot3` -> `SPACE` Up bei gehaltenem `Q` = `slot2` -> `Q` Up = `slot1` (**Tiefe <= 4..5**). | `leeted/R14_SENS_RULES.cfg`, `leeted/core/03_weap_qe.cfg`, `leeted/core/02_move-jmp_b.cfg` |
| 4 | **Nach Kaufen** | Automatische Rückkehr über `<hand;slot3;slot8;slot9` (`Decoy > Smoke > Messer`). | `leeted/R14_SENS_RULES.cfg`, `leeted/core/08_buy_eco.cfg` |
| 5 | **Buy-Menü Deadlock-Schutz** | `r14_b_role_buy_dn` & `r14_b_norm_cur_dn` führen `bm_open_reset` vor `bm_open_main` aus; `B` Up abgeflacht auf Depth `<= 5`. | `leeted/R14_SENS_RULES.cfg`, `leeted/core/02_move-jmp_b.cfg` |
| 6 | **`STRG` Spectator Map** | `bind "ctrl" "+duck"` & `bind "scancode224" "+duck"` nativ (wird bei Reboot durch `dkz-cs2-pro-restore.ps1` geschützt, `mouse3` bleibt `+ctrl_duck`). | `leeted/core/02_move-jmp_b.cfg`, `leeted/R14_FIXED_INPUT.cfg` |
| 7 | **`+ATTAX` Kettenbind & Post-Shot Crosshair** | `opt_attax_1` aktiv beim Start; **`opt_attax_chain_1`:** `+attack` (Token #1) -> `crosshair 0` -> Hooks & ATTAX-Prep -> **`crosshair 1` als letztes Glied**; **`opt_postshot_cross_1`:** nach `MOUSE1`-Release bleibt `CSH8ze...` aktiv bis `SPACE`, `Q` oder `W` das gewählte Crosshair (`cm_idle`) wiederherstellt. | `user/user_options.cfg`, `leeted/CROSS_MENU.cfg`, `leeted/R14_SENS_RULES.cfg` |
| 8 | **Standard & ATTAX Crosshair-Farben (`9/9`)** | `cl_crosshaircolor 5` + `selected_color` in `cm_idle`/`cm_ashow`; `r14_ch_keep` schützt Farben; `user_ch1..5` geben `selected_color cm_no` frei. | `leeted/CROSS_MENU.cfg`, `user/user_crosshairs.cfg`, `leeted/R14_SENS_RULES.cfg` |
| 9 | **HUD Weiß-Reset (`Depth <= 5`)** | `hh_saved` direkt `cl_hud_color 2`; `r14_q_do_dn/up` & `-qys_p1` setzen `cl_hud_color 2` auf Tiefe `<= 5`. | `leeted/core/03_weap_qe.cfg`, `leeted/R14_SENS_RULES.cfg` |
| 10 | **Sneak-Toggle, Tick/Netcode, Suite & Backup (`v1.33.7.008[beta]`)** | `SPACE+2xSHIFT` & `ALT+SHIFT` Freihand-Sneak (`Tiefe <= 4..5`); `F2`/`ALT+F2` Notes-Mirror; **`opt_extra_tick_1` (`1` STD + paralleler Windows-Netcode)** & **`opt_ragdolls_kills_1` (`1` STD)**; Suite (`GridStack + daisyUI`, 44-Zeilen-Board, Funktions-Popup, Profil-Diff-Guard), `LEETERM_WEB_TM` (`TuiCss`), Backup-Tresor `Dokumente\LEETED_BACKUPS\`. | `user/user_options.cfg`, `app/scripts/LEETED_Engine.ps1`, `app/scripts/LEETED_Backup.ps1` |

---

## 2. Source-2 Alias-Depth Budget & Boot-Kette (`v1.33.7.008[beta]`)

- **Source-2 Command-Depth:** Alle Ketten inkl. `+attax`-Kettenbind, Post-Shot-Restore, `SPACE 0.405` + `CSOBVA...`, Messer `0.21`, `E Flash>Smoke/Decoy`, `Q+SPACE` und Freihand-Sneak sind auf **Depth `<= 4..5`** abgeflacht (verifiziert via `verify_v008_cfg.py` und `verify_r14_depth5.py` für `depth_limit = 5, 6, 7, 8, None` mit `0` Fehlern — sowohl im `opt_preset_v008_new` Startstandard als auch im `opt_preset_v007_old` Fallback).
- **Kürzung & Cleanup (`90/10`):** Alle 11 Module unter `cfg/leeted/core/` schlank benannt (`00_kern.cfg` bis `09b_keymap.cfg`); unreferenzierte Legacy-Dateien (`R12.cfg`, `R12_FIXED_INPUT.cfg`, `R12_STATE.cfg`, `R12_USER_CROSS.cfg`) archiviert (behalten: `R12_HELP.cfg`).
- **Boot-Kette:** `cfg/valve.rc` -> `leeted/R14.cfg` -> `R14_STATE` / `R14_STATE_1` / `R14_STATE_2` -> `core/00_kern..09b_keymap` -> `CROSS_MENU` / `R14_HELP` -> `user/*.cfg` (`user_options.cfg` Sektion A..D + `user_notes_mirror.cfg`) -> `R14_FIXED_INPUT` -> `R14_SENS_RULES` -> `LEETED_R14_PRO_VALVE_RC_READY`.
- **Datei-Bestand Staging & Live `cfg/`:** `87` verifizierte `STRESS_TEST_R14_CFG.ps1`-Dateien (`passed: true`, `0` UTF-8 BOMs, `0` Runtime-Binds, `0` fehlende `//#info`).

---

## 3. Kern-Dateien SHA-256 (16-Zeichen-Präfix, Staging `cfg/`)

| Datei | Größe (Bytes) | SHA-256 Präfix (16 Zeichen) |
|:------|:--------------|:----------------------------|
| `valve.rc` | 2935 | `a5a3d1244104df05` |
| `autoexec.cfg` | 141 | `8087a93d90f0d46d` |
| `leeted/R14.cfg` | 3722 | `cda973aee8b95171` |
| `leeted/R14_STATE.cfg` | 601 | `786a6b758741bbaf` |
| `leeted/R14_STATE_1.cfg` | 40601 | `7e748446dc411bba` |
| `leeted/R14_STATE_2.cfg` | 39737 | `885b8c9f8fd5c9c4` |
| `leeted/CROSS_MENU.cfg` | 30204 | `c9ead93480e5f3e5` |
| `leeted/core/00_kern.cfg` | 9591 | `f181950e3a5584af` |
| `leeted/core/01_sens_j.cfg` | 34924 | `24019fd3dfc7da07` |
| `leeted/core/02_move-jmp_b.cfg` | 25257 | `084bf30b69c69f53` |
| `leeted/core/03_weap_qe.cfg` | 27688 | `986719265d60be1f` |
| `leeted/core/04_nade_34.cfg` | 4314 | `818bda4b301ac946` |
| `leeted/core/05_drop-g.cfg` | 9968 | `327fef565b98a455` |
| `leeted/core/06_rad_vox.cfg` | 4603 | `aa1223536511c3f0` |
| `leeted/core/07_hud_ins.cfg` | 2334 | `a4c370d69c611662` |
| `leeted/core/08_buy_eco.cfg` | 2579 | `6f20e4bd5e093df1` |
| `leeted/core/09_boot-man.cfg` | 4699 | `9b796d4491d37afe` |
| `leeted/core/09b_keymap.cfg` | 3566 | `8295cc850591a262` |
| `user/user_crosshairs.cfg` | 19631 | `05cf48ec69889e31` |
| `user/user_sens_profile.cfg` | 3884 | `a2d4b2e1e1a431fe` |
| `user/user_voice_calls.cfg` | 10137 | `305664cc734c9494` |
| `user/user_tactics_fkeys.cfg` | 12719 | `4c7045e7591e841d` |
| `user/user_options.cfg` | 12708 | `72a18b003785b3e6` |
| `user/user_notes_mirror.cfg` | 7178 | `d7f75be8a56d965c` |
| `leeted/R14_FIXED_INPUT.cfg` | 17581 | `2217baac8e4ad2c0` |
| `leeted/R14_SENS_RULES.cfg` | 16872 | `b589de13beb1e1c5` |

---

## 4. Querverweise im Ökosystem

- **Config-Header & Schalter:** `leeted/R14.cfg`, `leeted/R14_SENS_RULES.cfg`, `user/user_options.cfg` & `app/renderer/feature-map.json`
- **Test-Suite:** `STRESS_TEST_R14_CFG.ps1`, `AUDIT_R14_CFG.ps1`, `verify_r14_depth5.py` & `verify_v008_cfg.py`
- **Skills & Workflows:** `leeted-cs2-r14-pro-config`, `leeted-cs2-feature-toggles`, `leeted-game-feeling-backup`, `leeted-guide-tool-integration`, `dkz-leeted-release-pipeline`, `.agents/workflows/leeted-*.md`
- **Integrations-Blaupause:** `docs/PLUGIN_AND_GUIDE_INTEGRATION_BLUEPRINT.md` & `app/renderer/leeted-integration-manifest.json`
- **Handbücher & Hyperframes:** `LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.008.{html,pdf,_HELL.pdf}` & `LEETED_R14_MASTER_EXTENDED_BLAUPAUSE_HYPERFRAME_v1.33.7.008.{html,pdf,_HELL.pdf}`
- **Sicherungen:** `Dokumente\ltdd\00_README_MASTER_INDEX.md`, `07_INTEGRITY\SHA256_MANIFEST.json` & `Dokumente\LEETED_BACKUPS\`
