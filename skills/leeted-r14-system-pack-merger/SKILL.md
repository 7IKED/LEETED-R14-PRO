---
name: leeted-r14-system-pack-merger
description: Verschmilzt beliebige eigene/fremde CS2 User-Configs und Hardware-/Netzwerk-/Auflösungs-Telemetrie (4:3 vs 16:9 Y-Scale, Hz, DPI, CPU-Threads, LAN/WLAN/LTE) sicher in ein maßgeschneidertes LEETED™ R14 PRO System-Pack unter Erhalt aller 10 Gold-Garantien.
---

# LEETED™ R14 System-Pack Merger (`leeted-r14-system-pack-merger`)

> **Marken-Hoheit:** `LΞΞ7ΞÐ™` × `DEVKiTZ™` · **90/10-Regel (`§30`).**

## Wann einsetzen?
- Wenn eine neue oder fremde CS2-Config (z. B. nach Analyse durch `leeted-cs2-cfg-analyzer-scorer`) mit dem **R14 PRO Engine-Kern** verschmolzen werden soll.
- Beim Einrichten eines neuen Gaming-PCs mit anderer Auflösung (`4:3` `Y-Scale 1.50` vs. `16:9` `Y-Scale 1.00`), anderer Monitor-Hz, anderer CPU-Threadzahl oder LAN vs. WLAN/LTE.

## Ausführung

```powershell
python "C:\Users\BAZE²\.gemini\config\skills\leeted-r14-system-pack-merger\scripts\merge_r14_system_pack.py" `
  --r14-src "C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING\cfg" `
  --out-dir "C:\Temp\R14_MERGED_PACK" `
  --res 1280x960 --hz 999 --threads 12 --net lan --dpi 800 --sens 0.33
```

## Garantien beim Merge
- Schützt alle `core/00_kern..09b_keymap`, `R14_SENS_RULES.cfg` und `R14_DASHBOARD_LOCK.cfg`.
- Berechnet automatisch `sensitivity_y_scale` (`4:3` → `1.5`, `16:9` → `1.0`), `cl_net_buffer_ticks` (`lan` → `0/1`, `wlan/lte` → `1/2`), AFD-Fenster (`64..512 KB`) und Launch-Options (`-high -threads <N> -novid -freq <Hz> +fps_max <Hz> +exec valve.rc`).
- Übernimmt optionale `user_ch*.cfg`, `sensitivity` und persönliche Binds konfliktfrei in `user/` — **niemals** `cl_allow_multi_input_binds`-Konflikte oder Runtime-`bind`s.
- Führt am Ende automatisch `analyze_and_score_cfg.py` aus.
