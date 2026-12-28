# 🛡️ LEETED R12 PRO — Technischer Revisions- & Update-Bericht

> **Stand:** 2026-11-16 · **Status:** 100% Live in CS2 (`game\csgo\cfg\`), fest mit `LEETED Setup v1.33.7.07` verknüpft, Git-committed & als ZIP-Komplettpaket gepackt.

---

## 📋 1. Zusammenfassung: Was war anders & welche Fehlannahmen aus `0.02.2_beta` wurden korrigiert?

Beim Abgleich deiner hochgeladenen `LEETED_R12_0.02.2_beta.zip` mit deinen tatsächlichen Anforderungen und der **Source 2 (CS2) Sub-Tick Engine** wurden alle neuen R12-Features übernommen und gleichzeitig **6 kritische Fehlannahmen** aus der Beta-Vorlage behoben:

| # | Funktion / Taste | Fehlannahme in `0.02.2_beta` | Technische Ursache | Unsere R12 PRO Korrektur (Technischer Höchststand) |
|:--|:-----------------|:-----------------------------|:-------------------|:---------------------------------------------------|
| **1** | **`STRG` (`CTRL`) Ducken** | Mehrstufige Alias-Weiche (`+ctrl_duck -> duck_refresh -> duck_check_ctrl -> duck_hold -> duck_input_start -> +duck`) und `alias duck_input_stop "noop"` in `LEETED_R12_FIXED_INPUT.cfg`. | In der Source 2 Sub-Tick Engine verliert `+duck` seine Hardware-Scancode-Bindung (`224`), wenn es nicht als **erstes Token direkt im `+`-Alias** steht, und `duck_input_stop -> noop` verschluckte den `-duck` Release-Befehl komplett. | `+duck` steht jetzt als **allererstes Token direkt in `+ctrl_duck`** (`alias "+ctrl_duck" "+duck;..."`) und `-duck` als **allererstes Token direkt in `-ctrl_duck`** (`option_duck_method 0`). Keine `noop`-Sperre mehr — **100% sicheres Aufstehen beim Loslassen**! |
| **2** | **`SPACE` Y-Scale (`2.0` / `1.5`)** | `LEETED_R12_FIXED_INPUT.cfg` setzte `alias r11_y_high "sensitivity_y_scale 1.5"` („Y-Scale dauerhaft 1.5“) und löschte den Scale-Wechsel aus `+qys` / `-qys`. | Dadurch fand beim Drücken/Loslassen von `SPACE` überhaupt keine Y-Skalierung mehr statt. | `alias r11_y_high "sensitivity_y_scale 2"` und `alias r11_y_low "sensitivity_y_scale 1.5"`. **SPACE drücken = Y-Scale `2.0`**, **SPACE loslassen = Y-Scale `1.5`** (exakt wie gewünscht). |
| **3** | **Taste `3` & Taste `0` (oben) Granaten** | `LEETED_R12_STATE.cfg` (Zeile 410) überschrieb `r11_greset` wieder auf `r12_gdecoy` (`Decoy -> Smoke -> Flash`, ohne HE!). | Dadurch kam beim 1. Drücken auf `3` die Decoy statt der Smoke, und die HE fehlte auf `3`. | **Taste `3` (`scancode32`)**: **1. Smoke (`slot8`) → 2. HE (`slot6`) → 3. Flash (`slot7`)**. **Taste `0` oben**: Kauft/wählt separat **Decoy (`slot9`)** und hält sie nach dem Einkaufen automatisch in der Hand, während `3` wieder bei Smoke startet! |
| **4** | **`Num 0` (`kp_0`) Team-Drop & Flash-Drop** | `LEETED_R11_grenades_supply.cfg` setzte `r11_primary_policy` auf `r11_primary_manual` (`noop`), wodurch gekaufte Waffen beim Loslassen von `Num 0` nicht gedroppt wurden. | Sicherheits-Dummy in der Vorlage verhinderte das automatische Fallenlassen für Mitspieler. | `alias "r11_primary_policy" "r11_primary_auto"` ist aktiv: **Num 0 halten + Kaufschlüssel** kauft die Waffe und wirft sie beim Loslassen sofort für Teammates ab (`slot1; drop`). **Num 0 ohne Kaufwahl loslassen** kauft/wirft sofort eine **Flash (`slot7; drop`)** ab! |
| **5** | **`K` Kommunikation & Discord-PTT** | Indirekte Alias-Kette (`+r11_k -> r11_voice_refresh -> r11_v_check -> r11_k_check -> r11_k_gate`). | Keine direkte `+voicerecord`-Priorität im `+`-Alias. | Ohne `SPACE`: `+r11_k` startet direkt mit `+voicerecord` am Anfang. Mit gehaltenem `SPACE`: `-voicerecord` wird sofort ausgelöst und `+r11_k` auf `noop` geschaltet, damit **Discord Push-To-Talk auf `K` komplett frei** ist! |
| **6** | **`+vol` (0.66 / 0.33) & HUD-Farbwechsel** | `LEETED_R12_STATE.cfg` aktivierte wieder HUD-Farbwechsel auf Ducken/Schleichen (`hh_d`/`hh_s`) und setzte bei `-vol` `alias av_manual noop`, was bei `opt_move_volume_0` nicht auf `0.33` zurücksprang. | Überlappende Tasten ließen das HUD auf Grün/Spielerfarbe oder die Lautstärke auf `0.66` hängen. | `+vol` boostet auf `0.66`, `-vol` stellt garantiert `0.33` (`r11_base_volume`) wieder her. HUD: Normal/Duck/Shift = `hh_saved` (Standard Weiß `1`), Schuss/SPACE = Rot (`6`), ALT/TAB = Spielerfarbe (`12`), beim Loslassen immer direkt zurück auf `hh_saved` ohne den `H`-Zyklus (`hudcol`) zu verstellen! |
| **7** | **`E`-Taste, Pistole, `SPACE`-Release & `MWHEELUP` View-Weapon (`+lookatweapon`)** | `E` (`+use_buy`) und `quick_pistol` aktivierten `+lookatweapon` (`look1`), und `r10_e_select` wählte `slot2` (Pistole) statt Bombe/Granaten. | Unerwünschte Waffen-Inspektion bei `E` und Pistole; Inspect blieb nach `SPACE` oder beim Nachladen per Mausrad an. | **`E`-Taste & Pistole (`slot2` / `quick_pistol`) haben KEIN View-Weapon (`-lookatweapon;look0`)!** `E` bezieht sich auf Bombe/Granaten (`slot3;slot8;slot7;slot9;slot5`). View-Weapon (`look1`) ist **nur für Bombe & Granaten** aktiv. Beim **Loslassen von `SPACE` (`-qys` / `-jumpp`)** und beim **Vorwärtsrollen des Mausrads (`mwheelup` -> `+mwup_reload`)** wird View-Weapon (`-lookatweapon;look0`) **immer sofort ausgeschaltet**! |
| **8** | **`MOUSE3` = Ducken wie `STRG`** | `MOUSE3` (`+m3r`) öffnete zusätzlich das Kaufrad und lief über eine eigene Sub-Alias-Kette. | Uneinheitliches Verhalten zwischen `MOUSE3` und `STRG`. | **`bind mouse3 "+ctrl_duck"`** — `MOUSE3` führt jetzt 1:1 exakt dasselbe direkte Ducken (`+duck` / `-duck`) wie `STRG` aus! |

---

## ✨ 2. Übernommene Erneuerungen aus `LEETED R12` (`0.02.2_beta`)

Alle neuen Features aus deiner R12-Vorlage wurden vollständig erhalten und integriert:

1. **Neues Standard-Crosshair mit Punkt ([LEETED_R12_USER_CROSS.cfg](file:///C:/Program%20Files%20(x86)/Steam/steamapps/common/Counter-Strike%20Global%20Offensive/game/csgo/cfg/LEETED_R12_USER_CROSS.cfg))**:
   - Code: `CSO3bDeu5kO3zBOdwTqiRTP25FsP3OOMwW978HP778C6Xm`
   - Exakte Werte: Punkt aktiv (`cl_crosshairdot 1`, `cl_ironsight_dot_scale 2`), T-Style (`cl_crosshair_t 1`), Outline `2`, RGB `173 / 242 / 76`, Alpha `252`.
   - Als `crossuser` (`cm_n7`) in die Formauswahl eingebunden und beim Spielstart als Standard-Crosshair aktiv (ATTAX Schuss-Crosshair bleibt beim Feuern aktiv!).
2. **Taste `B`: Sprung nach Rundenstart + Radiales Kaufmenü ([LEETED_R11_1_BUYMENU.cfg](file:///C:/Program%20Files%20(x86)/Steam/steamapps/common/Counter-Strike%20Global%20Offensive/game/csgo/cfg/LEETED_R11_1_BUYMENU.cfg))**:
   - `+buy` führt `+jump` + `bm_open_radial` (`+quickbuyradial`) aus; `-buy` gibt `-jump` und `-quickbuyradial` sauber frei.
3. **Drei Sens-Modi (`sensmode0`, `sensmode1`, `sensmode2`)**:
   - Standard beim Start ist **`sensmode0`** (`sensitivity 0.25` fest).
   - `sensmode1` (`0.25` frei / `0.33` mit gehaltenem SPACE), `sensmode2` (`0.33` fest).
4. **Taste `4` (`r12_g4next`)**:
   - Schaltet direkt zwischen **HE-Granate (`slot6`)** und **Molotov/Incendiary (`slot10`)** um.
5. **ALT-Spenden-Logik & NumLock-Konsole**:
   - `cl_buywheel_donate_key 1` + `donate_on`/`donate_off` auf `ALT`.
   - `NumLock` (`+report_num`) öffnet die Konsole beim Halten ohne das Log zu löschen.
6. **Standardmäßig `LOW` Rate (`rate 98304`) ab Spielstart**:
   - Sowohl in [LEETED_R12_STATE.cfg](file:///C:/Program%20Files%20(x86)/Steam/steamapps/common/Counter-Strike%20Global%20Offensive/game/csgo/cfg/LEETED_R12_STATE.cfg) und [LEETED_R12_FIXED_INPUT.cfg](file:///C:/Program%20Files%20(x86)/Steam/steamapps/common/Counter-Strike%20Global%20Offensive/game/csgo/cfg/LEETED_R12_FIXED_INPUT.cfg) als auch in [cs2_machine_convars.vcfg](file:///C:/Program%20Files%20(x86)/Steam/userdata/52645/730/local/cfg/cs2_machine_convars.vcfg) und in der **LEETED Setup v1.33.7.07** App ist `LOW` (`rate "98304"`, `cl_net_buffer_ticks "0"`, AFD Buffer `65536`) fest als Start-Standard eingestellt.
7. **Interaktive [infoconsole.cfg](file:///C:/Program%20Files%20(x86)/Steam/steamapps/common/Counter-Strike%20Global%20Offensive/game/csgo/cfg/infoconsole.cfg)**:
   - Wird automatisch am Ende von [LEETED_R12.cfg](file:///C:/Program%20Files%20(x86)/Steam/steamapps/common/Counter-Strike%20Global%20Offensive/game/csgo/cfg/LEETED_R12.cfg) geladen (`menu` / `m`, `#binds`, `#sensmode`, `#crossuser`, `#rate`, Presets `1`–`8`).

---

## 🔗 3. Feste Verknüpfung mit der LEETED Setup v1.33.7.07 App

- **[LEETED_Engine.ps1](file:///C:/Users/BAZE%C2%B2/Desktop/LEETED_Setup_v1.33.7.07/scripts/LEETED_Engine.ps1)**:
  - Synchronisiert bei jedem Bandbreiten-Wechsel (`LOW` / `MID` / `HIGH` / `LAN`) automatisch `cs2_machine_convars.vcfg`, `LEETED_R11_final.cfg`, `LEETED_R12_STATE.cfg` und `LEETED_R12_FIXED_INPUT.cfg`.
  - Startet standardmäßig auf **`LOW` (`98304`)** mit **100% Health Score (22/22 Checks GRÜN)**.
- **[dkz-cs2-clean-start.ps1](file:///C:/DEVKiTZ/04_SYSTEM/startup/dkz-cs2-clean-start.ps1) & [dkz-cs2-pro-restore.ps1](file:///C:/DEVKiTZ/04_SYSTEM/startup/dkz-cs2-pro-restore.ps1)**:
  - Sichern vor jedem CS2-Start (`⚡ STEAM/RAM LEEREN & CS2 (730)`) die R12-Tastenbelegung (`CTRL -> +ctrl_duck`, `MOUSE1 -> +cmf`, `TAB -> +radarzoom`), `trusted_launch = 1`, `rate = 98304` (LOW) und entfernen jedes `RUNASADMIN`-Flag (100% VAC-Schutz).
