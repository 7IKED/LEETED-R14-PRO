# Implementierungsplan — LEETED™ R14 PRO & DEVKiTZ™ `v1.33.7.012[beta]`

> **Prinzip:** 90/10-Regel (`§30`) — nichts entfernen, alles Bewährte aus `v1.33.7.011[beta]` bewahren und gezielt ausbauen.  
> **Release:** `v1.33.7.012[beta]` · **Engine-Baseline:** `R14-GOLD-2026-12-12`

## 1. Ziele

1. **`Sens Scale` (`sensitivity_y_scale`):** Schnellwahl `0.5` · `1.0` · `1.5 ★ (4:3 STD)` · `2.0`, `4:3`/`16:9`-Paare sowie **stufenloser Slider (`0.10–3.00`) & freies Zahlenfeld (`0.10–5.00`)** in Main Hub, Tablet Companion & CS2 (`yscale_05`, `yscale_1`, `yscale_15`, `yscale_2`). `r14_y_lock` verhindert Überschreiben durch `Q`/`SPACE`/`J`.
2. **`Zoom Sens` (`zoom_sensitivity_ratio`):** Schnellwahl **`4:3 · 0.8123 ★`** & **`16:9 · 1.0`** plus **stufenloser Slider (`0.10–2.50`) & freies Zahlenfeld (`0.10–5.00`, 4 Nachkommastellen)** sowie `zsens_43` / `zsens_169`.
3. **Autostart & Live-Spiegelung:** `LEETED Setup.lnk`, `StartupApproved`, Scheduled Task `DEVKiTZ_LEETED_v1_33_7_77_Admin_Boot`, vollständiger `app/`-Sync (`resources\app\` + Top-Level), Anti-VAC-Check (`0` `RUNASADMIN`) und Single-Instance-Nachweis.
4. **Verifikation, Universelle Übergabe & Release:** Alle 4 Test-Gates, Screenshots, komplettes KI-neutrales Übergabe-Paket (`v1.33.7.012[beta]`), Git-Commits & Tags (`C:\DEVKiTZ` lokal, `7IKED/LEETED-R14-PRO` & `7IKED/LEETERM-WEB-TM` gepusht).
