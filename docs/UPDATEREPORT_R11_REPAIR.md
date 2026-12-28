# LEETED R11 Input & Sound Repair — Updatereport

**Stand:** 2026-11-12 · **Version:** R11 Repaired Release  
**Zielverzeichnis:** `game\csgo\cfg`

---

## 📋 Übersicht der durchgeführten Korrekturen

| Taste / Funktion | Altes Verhalten (Bug) | Neues Verhalten (Behoben) | Betroffene Datei |
|:---|:---|:---|:---|
| **STRG (Duck)** | Blieb nach Loslassen geduckt; beim zweiten Drücken invertiert (Duck bei Release, Stehen bei Press). | Zustandsloses Hold-to-Duck: Drücken = `+duck`, Loslassen = zuverlässig `-duck`. Kein Hängenbleiben mehr möglich. | `LEETED_R11_input.cfg` |
| **K (Voice / PTT)** | Voice ging erst aus, wenn SPACE gedrückt wurde. | K sendet beim Drücken `+voicerecord` und beim Loslassen sofort `-voicerecord`. Bei gehaltenem SPACE ist K stummgeschaltet (Discord-PTT frei). | `LEETED_R11_input.cfg` |
| **SPACE (Sensitivity)** | War phasenversetzt (1.5 bei Drücken, 2.0 bei Release). | Drücken = `sensitivity_y_scale 2`, Loslassen = `sensitivity_y_scale 1.5`. | `LEETED_R11_input.cfg` |
| **B (Buy / Jump)** | Radiales Menü und Sprung ohne saubere Freigabe. | B führt Sprung aus und öffnet das Radial-Kaufmenü; beim Loslassen werden Menü und Sprung sauber freigegeben. | `LEETED_R11_input.cfg` |
| **Num 0 (Waffendrop Teammates)** | Auto-Drop war durch `r11_primary_manual` blockiert. | `r11_primary_auto` aktiviert: Bei gehaltener Num 0 und Kauf einer Waffe wird diese sofort für den Teammate abgeworfen. | `LEETED_R11_grenades_supply.cfg` |
| **Num 0 (Flash Fallback)** | Flash kaufen & werfen. | Wird Num 0 ohne Kauf losgelassen, wird eine Flash gekauft und sofort abgeworfen. | `LEETED_R11_grenades_supply.cfg` |
| **+vol (Lautstärke-Boost)** | Nach Loslassen von `+vol` blieb das Spiel laut auf `0.66`. | Drücken = Boost auf `0.66`, Loslassen = sicherer Fallback auf den Basiswert (`0.33` bzw. `0.22`). | `LEETED_R11_hud_audio.cfg` |
| **HUD-Schussfarbe** | Vorher invertiert oder uneinheitlich. | Schießen (Halten MOUSE1) schaltet HUD auf **Rot** (`cl_hud_color 6`), Loslassen schaltet sofort auf **Weiß** (`cl_hud_color 1`). | `LEETED_R11_hud_audio.cfg` |
| **Spielerfarbe (Radar/HUD)** | Trat bei Duck und Sprint auf. | Spielerfarbe (`cl_hud_color 12`) wird **exklusiv** nur noch bei `ALT` (`+cmalt`) und `TAB` (`+radarzoom`) eingeblendet. | `LEETED_R11_hud_audio.cfg` |
| **Taste 3 & 0** | Granaten & Decoy. | 3 = Smoke → HE → Flash; 0 = Decoy direkt in die Hand. | `LEETED_R11_grenades_supply.cfg` |
| **Interaktives Konsolen-Menü** | Fehlte vollständig. | `infoconsole.cfg` integriert: Interaktives Menü (`menu` / `m`), Schnell-Navigation (1-8), alle 177 Befehle (#befehl), alle Binds (#binds) & Presets. | `infoconsole.cfg` |

---

## 📦 Bereitgestellte Pakete

1. **Aktiv im Live-Steam-Verzeichnis gepatcht:**
   * `C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg\`
     * `infoconsole.cfg` (519 Zeilen, menügesteuert)
     * `LEETED_R11_input.cfg` (STRG-Duck, Voice Taste K, Space Sens Y-Scale)
     * `LEETED_R11_hud_audio.cfg` (Rot beim Feuern, Weiß bei Release, Spielerfarbe auf ALT/TAB, Audio-Boost Release)
     * `LEETED_R11_grenades_supply.cfg` (Num 0 Auto-Drop für Teammates)
     * `LEETED_R11_final.cfg` (Automatischer Aufruf von `exec infoconsole.cfg`)
     * `autoexec.cfg`
2. **Original-Backup gesichert unter:**
   * `game\csgo\cfg\backup_r11_pre_fix\`
3. **Komplettes ZIP-Paket auf dem Desktop:**
   * `C:\Users\BAZE²\Desktop\LEETED_R11_REPAIR_KOMPLETTPAKET.zip` (42 KB, enthält alle CFGs, Skripte & Report)

---

## 🚀 Aktivierung & Konsolen-Steuerung

In der CS2-Konsole einmal ausführen:
```cs
exec autoexec.cfg
```
(Oder CS2 starten. Die Konsole meldet `LEETED_R11_REPAIRED_READY` und lädt automatisch `infoconsole.cfg`.)

* Tippe **`menu`** für das interaktive Hauptmenü.
* Tippe **`1`** bis **`8`** für Submenüs (Video, Audio, Radar, Maus, Netzwerk, Binds, Aktionen, Presets).
* Tippe **`0`** oder **`zurueck`** für das Hauptmenü.
* Tippe **`#<befehl>`** für Sofort-Hilfe mit CS2 Standard, LEETED Standard und Spieler-Empfehlungen.
