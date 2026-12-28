# LEETERM[WEB]™* — `TuiCss` Terminal-Workstation (`v1.33.7.008[beta]`)

> **Release:** `v1.33.7.008[beta]` · **Engine Baseline:** `R14-GOLD-2026-12-12` · **Server:** `Port 1337`  
> **Vollständiges CS2 R14 PRO Binds & Kombos Handbuch:** [`7IKED/LEETED-R14-PRO` (`README.md`)](https://github.com/7IKED/LEETED-R14-PRO#readme)  
> **GitHub Release:** [`LEETERM-WEB-TM v1.33.7.008-beta`](https://github.com/7IKED/LEETERM-WEB-TM/releases/tag/v1.33.7.008-beta)

![Release](https://img.shields.io/badge/Release-v1.33.7.008%5Bbeta%5D-fa1e4e?style=flat-square)
![UI](https://img.shields.io/badge/UI-Offline%20TuiCss%20(0%20GridStack)-00b86b?style=flat-square)
![Port](https://img.shields.io/badge/Server-127.0.0.1%3A1337-3b82f6?style=flat-square)

---

## Highlights in `v1.33.7.008[beta]`

| Feature | Beschreibung |
|:--------|:-------------|
| **Offline `TuiCss` Terminal-Workstation** | `index.html` & `gamemode.html` komplett auf offline [`vendor/tuicss/tuicss-leeted.css`](vendor/tuicss/tuicss-leeted.css) aufgebaut (kein GridStack, 0 CDN-Abhängigkeiten) |
| **Duck Search + lokaler `/cfg`-Filter** | Bottom-Edge Adressleiste mit DuckDuckGo-Websuche, URLs & Bangs; `/cfg <begriff>` filtert lokal alle R14-Binds & Module |
| **44-Zeilen-Telemetrie-Board** | Live-Hardware-, Kernel-, Netcode/AFD-, Maus/GPU- und CS2-/Backup-Statusdaten via `/api/sysinfo` |
| **CS2 Feature Toggles Popup (`/api/cfg-options`)** | Modulares Umschalten der `v1.33.7.008` Alt/Neu-Haupt- und Subfunktionen direkt aus der Oberfläche |
| **Game-Feeling Backup Vault (`/api/backups`)** | Integration des festen Tresorpfads `Dokumente\LEETED_BACKUPS\` inkl. Snapshot-Status & Restore-Steuerung |
| **`[ESC]` Slide-Up Command Drawer** | Schneller Terminal-Zugriff auf R14 PRO Binds, Reflex/Kontrast, Tick/Rate-Sync & LAN/Tablet-Steuerung |
| **Taktik-Board & Pro-Links** | `taktik.html`, `Discord PiP`, `TeamSpeak 3`, `CS2 Server Picker`, `GAME MODE`, `Clean & CS2 Start (730)` |

---

## Quick Start

```bash
git clone https://github.com/7IKED/LEETERM-WEB-TM.git
cd LEETERM-WEB-TM
node leeterm-server.js
# -> http://127.0.0.1:1337
```

---

## Verwandte Repositories

- [`7IKED/LEETED-R14-PRO`](https://github.com/7IKED/LEETED-R14-PRO) — **LΞΞ7ΞÐ™ R14 PRO** Config (`Depth <= 5`, `0.00ms SDL`), vollständiges **Binds & Kombos Handbuch** auf der Startseite, Desktop Suite (`GridStack + daisyUI`) & Backup-Tresor
- [`7IKED/LEETED-BRAND-SUITE`](https://github.com/7IKED/LEETED-BRAND-SUITE) — LEETED™ GSI, Demo Parser & DEVKiTZ Tools Suite
