---
name: leeted-cs2-feature-toggles
description: LEETED™ (LΞΞ7ΞÐ™) Architektur- und Betriebs-Skill für die modularen v1.33.7.008[beta] Old/New & Subfunction Pointer-Switches (opt_* & opt_sub_* in cfg/user/user_options.cfg, feature-map.json, /api/cfg-options), +attax Kette (+attack -> crosshair 0 -> ... -> crosshair 1), Post-Shot CSH8ze..., SPACE 0.405 + CSOBVA..., Knife r14_knife_attax_021, E Flash>Smoke / Decoy>Waffe, Tick 1 + Windows Netcode und Source-2 Depth <= 5.
---

# LEETED™ CS2 Feature- & Subfunktions-Umschalter (`leeted-cs2-feature-toggles`)

> **Marken-Hoheit:** **`LEETED™` (`LΞΞ7ΞÐ™`)** · *Eine DEVKiTZ™ (DkZ™) Entwicklung.*  
> **Ziel-Release:** `v1.33.7.008[beta]` auf Engine-Baseline `R14-GOLD-2026-12-12`  
> **Zentrale Dateien:** [user_options.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_options.cfg) · [feature-map.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/feature-map.json) · [CROSS_MENU.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/CROSS_MENU.cfg) · [R14_SENS_RULES.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/R14_SENS_RULES.cfg)

---

## 1. Kernprinzip: Pointer-Switch Pattern (`opt_*` & `opt_sub_*`)

In Source 2 (`CS2`) sind **keine Runtime-`bind`-Befehle innerhalb von Aliasen erlaubt** (`runtimeBinds: 0`). Alle Umschaltungen zwischen **NEU (`_1` = `v1.33.7.008` Standard)** und **ALT (`_0` = `R14-GOLD` / Legacy)** sowie alle granularen **Subfunktionen (`opt_sub_*`)** laufen ausschließlich über **Alias-Pointer-Rebinding** mit harter Rekursionstiefe **`Depth <= 5`**.

### Regeln für jede neue Umschalt-Option

1. **Master- & Subfunction-Schalter** in [user_options.cfg](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_options.cfg) starten bei `v1.33.7.008[beta]` auf `_1` (NEU).
2. **`opt_preset_v008_new`** setzt alle neuen Haupt- und Subschalter auf `_1`; **`opt_preset_v007_old`** stellt den kompletten `R14-GOLD` Stand (`_0`) per einem Befehl wieder her.
3. Jede Zeile besitzt ein vorangestelltes `//#info (...)`, ist `<= 295` Zeichen lang und UTF-8 ohne BOM.
4. UI-Synchronisation erfolgt bidirektional über [feature-map.json](file:///C:/DEVKiTZ/01_PROJECTS/LEETED_R14_STAGING/app/renderer/feature-map.json) und `GET/POST /api/cfg-options`.

---

## 2. Übersicht der `v1.33.7.008[beta]` Funktionsgruppen

| Gruppe | Haupt-Switch | Subfunktionen (`opt_sub_*`) | NEU (`_1` Default) | ALT (`_0`) |
|:--|:--|:--|:--|:--|
| **`+attax` Schuss-Kette** | `opt_attax_chain` | `opt_attax`, `opt_attax_recoil` | `+qyf` (`+attack` Token #1) -> `crosshair 0` (`cm_hide`) -> Hooks & `cm_ashow_prep` -> **`crosshair 1` als letztes Kommando** | Direktsprung (`r14_attax_old_dn`) |
| **Post-Shot Crosshair** | `opt_postshot_cross` | — | `-cmf` setzt `CSH8ze...` + armt `r14_ps_rst = cm_idle`; aktiv **bis `SPACE`, `Q` oder `W`** | `-cmf` springt sofort auf `cm_idle` |
| **`SPACE` Move-Sens & Cross** | `opt_space_sens_0405` | `opt_sub_space_cross`, `opt_space_firstjump` | Nur solange `SPACE` gehalten: `0.405` + `CSOBVA...`; beim Loslassen `0.33` + `cm_idle` (bzw. Knife) | `0.41` ohne `CSOBVA...` |
| **Messer-Modus (`0.21`)** | `opt_knife_attax_021` | `opt_sub_knife_sens`, `opt_sub_knife_cross` | `r14_knife_attax_021` kombiniert `cm_ashow` + `0.21` (ohne `SPACE`); `SPACE` überstimmt auf `0.405` | Basis-Sens ohne `0.21`-Kombi |
| **`E` Utility-Kette** | `opt_e_flash_decoy` | `opt_sub_e_hold_flash`, `opt_sub_e_rel_decoy` | Hold: `<hand;slot3;slot8;slot7` (**Flash > Smoke**); Release: `...;slot2;slot1;slot9` (**Decoy > Primary > Pistol**) | Hold: `C4>Decoy>Flash>Knife`; Release: `Smoke` |
| **Start-Netcode & Ragdolls** | `opt_extra_tick` (`0/1/2`) | `opt_ragdolls_kills` (`1/0`) | `opt_extra_tick_1` (`cl_net_buffer_ticks 1` + Win-Net-Sync) & `opt_ragdolls_kills_1` (`cl_predict_kill_ragdolls true`) | `_0` (`0` Ticks / `false`) |

---

## 3. Exakte Crosshair-Sharecodes & Sequenzen

### 3.1 Post-Shot Crosshair (`CSH8zeBWBNJswKDHBkprsDzuiYrYLqixknA83HG2tS724T`)

- **Wann aktiv:** Direkt beim Loslassen von `MOUSE1` (`-cmf`), sofern `opt_postshot_cross_1` aktiv ist.
- **Wann beendet:** Exakt beim nächsten Drücken von **`SPACE`** (`+qys`), **`Q`** (`+qyq`) oder **`W`** (`+r14_w_fwd`) über den Restore-Pointer `r14_ps_rst` (setzt sich danach auf `noop` zurück).
- **Aufgeschlüsselte ConVars (auf `_p1`/`_p2` < 250 Zeichen gesplittet):**
  ```cfg
  cl_crosshairstyle 1;cl_crosshair_recoil 0;cl_crosshairdot 0;cl_crosshair_t 0;cl_crosshair_gap 4;cl_crosshair_length 1;cl_crosshair_thickness 1;cl_crosshair_drawoutline 2;cl_crosshaircolor 5;cl_crosshaircolor_r 255;cl_crosshaircolor_g 0;cl_crosshaircolor_b 0;cl_crosshaircolor_a 255;cl_crosshairoutline_r 0;cl_crosshairoutline_g 0;cl_crosshairoutline_b 0;cl_crosshairoutline_a 255;crosshair 1
  ```

### 3.2 `SPACE` Move-Crosshair (`CSOBVAa3zJrthBE9S3RQCeRrQ7RjoOAoD55HMs9iJUsfLW`)

- **Wann aktiv:** Ausschließlich solange **`SPACE`** gedrückt ist (mit `opt_sub_space_cross_1`), unabhängig von `Q`.
- **Priorität:** Überschreibt temporär sowohl Normal- als auch Messer-Crosshair (`Q+SPACE` nutzt `0.405` + `CSOBVA...`; `SPACE`-Release wechselt bei `Q+SPACE` zu `slot2` + `0.33` + `cm_idle`).
- **Aufgeschlüsselte ConVars:**
  ```cfg
  cl_crosshairstyle 2;cl_crosshair_recoil 1;cl_crosshairdot 0;cl_crosshair_t 0;cl_crosshair_gap -57;cl_crosshair_length 255;cl_crosshair_thickness 1;cl_crosshair_drawoutline 2;cl_crosshaircolor 5;cl_crosshaircolor_r 255;cl_crosshaircolor_g 0;cl_crosshaircolor_b 0;cl_crosshaircolor_a 64;cl_crosshairoutline_r 255;cl_crosshairoutline_g 255;cl_crosshairoutline_b 255;cl_crosshairoutline_a 255;crosshair 1
  ```

---

## 4. API & Live-Reload Ablauf (`feature-map.json` <-> `/api/cfg-options`)

1. **Lesen:** `GET /api/cfg-options` liest das Schema aus `feature-map.json` plus die aktuell aktiven Werte aus `cfg/user/user_options.cfg`.
2. **Schreiben:** `POST /api/cfg-options` mit `{"updates": {"opt_postshot_cross": 1, "opt_sub_space_cross": 1}, "preset": "v008_new"}` aktualisiert `user_options.cfg` sowohl im Staging als auch im Live-CS2-`cfg/user/`-Ordner (ohne BOM!).
3. **Live-Reload im laufenden CS2:** Im Spiel **`[EINFG]` (`INS`)** drücken (führt `exec user/user_options.cfg` / Refresh in `< 8 ms` aus) oder `leeted_opts` in der Konsole ausgeben.
4. **Windows-Parallel-Sync bei Tick:** Wird `opt_extra_tick` über Suite/Web geändert (`tick_ragdoll_set`), synchronisiert `LEETED_Engine.ps1` parallel `TcpAckFrequency`, `TcpNoDelay`, `TcpDelAckTicks` und `NetworkThrottlingIndex` (`0xffffffff` bei Tick `0`, `10` bei Tick `1`/`2`).

---

## 5. Pflicht-Verifikation nach jeder Switch-Änderung

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\STRESS_TEST_R14_CFG.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\AUDIT_R14_CFG.ps1"
python "C:\Users\BAZE²\.gemini\antigravity\brain\7a8d2802-8144-4c70-a951-9b483c2e93c9\scratch\verify_v008_cfg.py"
```

Jeder Testlauf muss `0` Fehler bei `depth_limit = 5`, `missingInfo = 0`, `runtimeBinds = 0`, `bomFiles = 0` sowie ein fehlerfreies Zurückschalten zwischen `opt_preset_v008_new` und `opt_preset_v007_old` nachweisen.
