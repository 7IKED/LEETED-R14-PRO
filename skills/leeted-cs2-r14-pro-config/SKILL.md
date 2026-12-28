---
name: leeted-cs2-r14-pro-config
description: LEETED™ R14 PRO CS2 Source 2 Config-Architektur & verifizierte Engine Baseline R14-GOLD-2026-12-12 (cfg/valve.rc, cfg/leeted/R14_SENS_RULES.cfg, Source-2 Depth <= 6..7, 10 Engine-Garantien, //#info (wert), ATTAX/Crosshair-Farbschutz, HUD-Reset & Buy-Deadlock-Schutz).
---

# LEETED™ R14 PRO — CS2 Source 2 Config-Architektur (`R14-GOLD-2026-12-12`)

> **Verbindlicher Referenz-Stand (Erster vollständig verifizierter Referenz-Stand):** `R14-GOLD-2026-12-12`  
> **Baseline-Dokumentation:** `C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\ENGINE_BASELINE_2026-12-12.md`  
> **Git-Anker (Repo `C:\DEVKiTZ`):** Branch `feat/goal-universal-project-recovery-v2` · Annotiertes Tag `leeted-r14-engine-gold-2026-12-12`

---

## 1. Kernarchitektur & Boot-Kette

- **Einstieg:** `cfg/valve.rc` (statt `autoexec.cfg`-Abhängigkeit; `autoexec.cfg` minimal/clean) -> `exec leeted/R14.cfg`.
- **Naming & Präfixe:** Alle Moduldateien unter `cfg/leeted/*.cfg` und `cfg/leeted/core/*.cfg` ohne `LEETED_`-Präfix (`R14.cfg`, `R14_STATE.cfg`, `R14_STATE_1.cfg`, `R14_STATE_2.cfg`, `R14_FIXED_INPUT.cfg`, `R14_SENS_RULES.cfg`, `R14_HELP.cfg`, `CROSS_MENU.cfg`).
- **Source-2 Depth-Budget (`v1.33.7.007[beta]`):** Kritische Input-Ketten (`+qys`/`-qys`, `+qyq`/`-qyq`, `+speed`/`-speed`, `+cmf`) in `leeted/R14_SENS_RULES.cfg` und `leeted/core/02_move-jmp_b.cfg` auf **Alias-Tiefe `<= 4..5`** abgeflacht (verifiziert für `depth_limit = 5, 6, 7, 8, None` mit `0` Fehlern).
- **Kürzung & Core-Struktur (`cfg/leeted/core/`):** `00_kern.cfg`, `01_sens_j.cfg`, `02_move-jmp_b.cfg`, `03_weap_qe.cfg`, `04_nade_34.cfg`, `05_drop-g.cfg`, `06_rad_vox.cfg`, `07_hud_ins.cfg`, `08_buy_eco.cfg`, `09_boot-man.cfg`, `09b_keymap.cfg` (unreferenzierte `R12*.cfg` außer `R12_HELP.cfg` archiviert).
- **Syntax-Standards (Pflicht in jeder `.cfg`):**
  - **100% `//#info (...)`** unmittelbar vor jedem ausführbaren Statement (`AUDIT_R14_CFG.ps1`: `missingInfo: 0`).
  - **UTF-8 ohne BOM**, Zeilenlänge `<= 300` Zeichen (Ausnahme `infoconsole_*`-Ausgabe), pro Datei `< 50.000` Bytes (`64 KB` Cbuf-Limit).
  - **0 Runtime-`bind`s inside Aliases** (`STRESS_TEST_R14_CFG.ps1`: `runtimeBinds: 0`, ausschließlich Pointer-Rebinding via `alias`).
  - **First-Token Rule:** Bewegungs-/Duck-Aliase starten exakt mit `+forward`/`-forward` (`+r14_w_fwd`) bzw. `+duck`/`-duck` (`+ctrl_duck`).

---

## 2. Die 10 verbindlichen Engine-Garantien (`R14-GOLD-2026-12-12`)

1. **Sens State-Machine (`R14_SENS_RULES.cfg` + `02_move-jmp_b.cfg`, Tiefe `<= 5`):**
   - `SPACE` Down = `0.41` (4:3, `user_sens_43_high`) / `0.50` (16:9); `SPACE` Up = `0.33` (außer aktiver Fire-State).
   - `MOUSE1` = `0.205` (4:3) / `0.25` (16:9), bleibt nach `MOUSE1` Up sticky (`r14_sens_fire_off = noop`) bis `SPACE`, `Q` oder `W` gedrückt wird.
   - `Q` Down (`r14_sx_q_act` direkt auf `+qyq` Ebene 1) resettet **nur** `0.205 -> 0.33` und ist `noop`, solange `SPACE` gehalten wird (`0.41` bleibt geschützt).
   - `W` Down (`+r14_w_fwd` mit `+forward;r14_sx_w_act`) resettet auf `0.33` (und ist `noop` während `SPACE`).
   - `ALT+N` Zyklus bis `5/5 Dynamisch` (`r14_altn_apply_m5_p1/p2` in `R14_SENS_RULES.cfg`) stellt die Gold-FSM wieder her.
2. **`E` im Stand vs. Bewegung (`03_weap_qe.cfg` + `R14_SENS_RULES.cfg`):**
   - **Stehend Hold:** `<hand;slot3;slot7;slot9;slot5` (`C4 > Decoy > Flash > Messer`) + `+use` + `+lookatweapon` (`cl_use_opens_buy_menu 0`, kein `buymenu`).
   - **Stehend Release:** `<hand;slot3;hand>;slot2;slot1;<hand;slot8` (`Smoke`, Fallback Primary/Pistol/Messer) + `-lookatweapon`.
   - **Mit `W`, `SHIFT` oder Sneak-Latch:** Nur Tür-Interact (`+use` / `-use`, kein Waffen-/Granatwechsel).
3. **`Q`, `Q+E`, `Q+SPACE` & `SPACE`-Release (`Depth <= 4..5`):**
   - `SPACE` Down alleine löst keinen Waffenwechsel aus; `SPACE` Up alleine (ohne `Q`) ruft `best_weapon` (`slot1`) auf, außer gesperrt durch `MWheelUp` (`+r14_mwup` -> `r14_qs_lock_wpn`) oder `MOUSE1`.
   - `Q` alleine = Pistole (`slot2`), `Q` Up = `best_weapon` (`slot1`).
   - `Q+E` wechselt sauber Pistole <-> Messer (`q_cancel` aus `r14_qe_to_knife`/`r14_qe_to_pistol` entfernt).
   - `Q+SPACE` oder `SPACE+Q` = direkt Messer (`slot3`): `SPACE` Up bei gehaltenem `Q` zieht `slot2` (`r14_sp_k_pistol` Tiefe 3), anschließendes `Q` Up geht auf `slot1` (`best_weapon` Tiefe 5); `Q` Up mid-jump hält `slot3` bis `SPACE` Up -> `slot1` — außer gesperrt durch `MWheelUp`/`MOUSE1`.
4. **Nach Kaufen (`bm_done` / `rdygo`):**
   - Einheitliche Rückkehr über `<hand;slot3;slot8;slot9` (`Decoy > Smoke > Messer`).
5. **Buy-Menü Deadlock-Schutz (`B`):**
   - `r14_b_role_buy_dn` und `r14_b_norm_cur_dn` führen stets `bm_open_reset` vor `bm_open_main` aus; `B` Up (`bm_done`) abgeflacht auf Depth `<= 6`.
6. **`STRG` Spectator-Map:**
   - `bind "ctrl" "+duck"` und `bind "scancode224" "+duck"` nativ (Spectator-Map im Toten-Zustand; `mouse3` behält `+ctrl_duck`).
7. **ATTAX Crosshair aktiv beim Boot:**
   - `user/user_options.cfg` setzt `opt_attax_1` + `opt_user_attax_save_1` (`cm_agate = cm_atk`, aktiv beim Start + auf `MOUSE1`).
8. **Standard & ATTAX Crosshair-Farben (`9/9`):**
   - `CROSS_MENU.cfg` & `R14_SENS_RULES.cfg` erzwingen `cl_crosshaircolor 5` + `selected_color` in `cm_idle`/`cm_ashow`; `cm_nc0..8` & `cm_end*` sind flach zu `cm_idle`; `r14_ch_keep` schützt Farben bei `SPACE`/`Q`; `user_ch1..5` (`user/user_crosshairs.cfg`) entsperren `selected_color cm_no`.
9. **HUD Weiß-Reset (`Depth <= 6`):**
   - `r14_q_norm_dn/up` & `r14_q_do_dn/up` nutzen flaches `hud_shoot_red` / `hud_base_white` -> stets `cl_hud_color 2` (Weiß) nach jeder `SPACE+Q`-Reihenfolge.
10. **Synchronisierte Live ConVars & Rates:**
    - `rate "393216"` konsistent in `R11_final`, `R13_FIXED_INPUT`, `R13_STATE`, `R14_FIXED_INPUT`, `R14_STATE_2`; `opt_kontrast_verdeckung_1` aktiv.

---

## 3. Weitere Kern-Module & Binds

- **Y-Scale & Action-Sens (`01_sens_j.cfg`):** Y-Scale `1.5` Lock (4:3), Taste `J` (2. Funktionsebene Pfeiltasten + Crosshair-Lock-Stufe `[AUS]`).
- **Bewegung & Freihand Sneak-Toggle (`02_move-jmp_b.cfg` / `05_drop-g.cfg`):** `SPACE+2xSHIFT` (Fall A & B) & `ALT+SHIFT` halten `+sprint` **auch nach Loslassen des initialen `SPACE`** freihand ON (`r14_snk_arm_next_sp`, Tiefe `<= 4..5`); Cancel sofort via `MOUSE1`, `3. SHIFT` oder nächsten `SPACE`. `G`/`SPACE+G` Graffiti, `ALT+B` Silent-Jump Toggle.
- **Waffenhand & Viewmodel (`03_weap_qe.cfg` / `user/moddleview/user_modelview.cfg`):** `Q+SPACE -> slot3 -> SPACE-Up slot2 -> Q-Up slot1` (Depth `<= 5`), `ALT+H` Viewmodel-Zyklus, `ALT+K` Waffenhand-Switch.
- **Notes-Mirror & Suite Persistenz (`user_notes_mirror.cfg` / `gamemode.html`):** `PAUSE` (`scancode72`) öffnet 4-Ordner-Notes in CS2 (`F1`/`F2` unbind für Votes; `F12`/`ROLLEN` Tablet Live-Sync). Modulares GameMode Overlay (12-Spalten Layout), Windows/CS2 `LOW 98304` (`64KB AFD`) GameMode Throttle, Setup-Profile (`SETUP_PROFILES.json`), Boot-Persistenz ohne Auto-Reset (`-ResetDefaults` nur explizit).
- **Voice, Taktik & Hilfe (`user_voice_calls.cfg`, `user_tactics_fkeys.cfg`, `R14_HELP.cfg`):** `ENTER`/`ALT+ENTER` Chat, `RCTRL` + `F3..F12` Taktik-F-Tasten, `NUM` (`scancode83`: `say !allstar`), `I` Live-Info, `ALT+I` Bedienungsanleitung, `EINFG`/`INS` Console-Open + Refresh + Hide.

---

## 4. Pflicht-Verifikation nach jeder `.cfg`-Änderung

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\STRESS_TEST_R14_CFG.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\AUDIT_R14_CFG.ps1"
```

Zielwerte: `passed: true`, `simFailures: 0`, `bomFiles: 0`, `oversizedFiles: 0`, `runtimeBinds: 0`, `missingInfo: 0`.
