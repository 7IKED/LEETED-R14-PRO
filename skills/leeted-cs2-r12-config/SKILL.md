---
name: leeted-cs2-r12-config
description: LEETED™ R12 PRO Legacy-Referenz — verweist verbindlich auf R14 PRO & Engine Baseline R14-GOLD-2026-12-12 (cfg/valve.rc, cfg/leeted/R14_SENS_RULES.cfg, Depth <= 6..7, 10 Engine-Garantien).
---

# LEETED™ R12 PRO Config-Architektur — Upgrade auf `R14-GOLD-2026-12-12`

> **Hinweis:** R12 PRO wird produktiv durch **LEETED™ R14 PRO** mit der verifizierten Engine Baseline **`R14-GOLD-2026-12-12`** (*Erster vollständig verifizierter Referenz-Stand*) abgelöst.  
> **Git-Tag (`C:\DEVKiTZ`):** `leeted-r14-engine-gold-2026-12-12` (Branch `feat/goal-universal-project-recovery-v2`)

## Wichtigste Änderungen gegenüber R12 / Vor-Gold

1. **Verankerte Gold-Regeldatei:** `cfg/leeted/R14_SENS_RULES.cfg` (geladen nach `R14_FIXED_INPUT.cfg` in `leeted/R14.cfg`), hält alle kritischen Ketten im Source-2 Depth-Budget `<= 6..7`.
2. **Sens State-Machine:** `SPACE` Down = `0.41` (4:3) / `0.50` (16:9), `SPACE` Up = `0.33`, `MOUSE1` = `0.205` (4:3) sticky bis `SPACE`/`Q`/`W`, `Q` Down nur `0.205 -> 0.33`, `W` Down (`+r14_w_fwd` mit `;r14_sx_w_act`) -> `0.33`, `ALT+N` `5/5` behält Gold-FSM.
3. **`E` / `Q` / `SPACE` / `B`:** `E` Hold = `C4 > Decoy > Flash > Messer`, `E` Release = `Smoke` (+ Fallback); `Q`/`SPACE`/`Q+SPACE` in beliebiger Loslass-Reihenfolge -> `best_weapon` (`slot1`) außer `MWheelUp`/`MOUSE1`; Nach Kaufen = `Decoy > Smoke > Messer`; `B` mit `bm_open_reset` Deadlock-Schutz.
4. **Input, ATTAX, Crosshair & HUD:** `STRG`/`scancode224` nativ `+duck` (Spectator-Map); `opt_attax_1` aktiv beim Start; `9/9` Standard- & ATTAX-Crosshair-Farben (`cl_crosshaircolor 5` + `r14_ch_keep`); HUD Weiß-Reset (`cl_hud_color 2`); `rate "393216"` & `opt_kontrast_verdeckung_1`.

## Vollständige Spezifikation

- Skill (lokal): `C:\Users\BAZE²\.gemini\config\skills\leeted-cs2-r14-pro-config\SKILL.md`
- Skill (Pack): `C:\DEVKiTZ\01_PROJECTS\LEETED_R14_SKILLPACK_EXPORT\skills\leeted-cs2-r14-pro-config\SKILL.md`
- Baseline & Hashes: `C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\ENGINE_BASELINE_2026-12-12.md`
- Stress-Test & Audit: `C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\STRESS_TEST_R14_CFG.ps1` & `AUDIT_R14_CFG.ps1`
