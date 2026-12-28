# Upload- & Release-Anleitung — `LEETED-R14-PRO` (`v1.33.7.013[beta]`)

Dieses Repository ist **100 % eigenständig**, datenschutzbereinigt (`0` Secrets, `0` `.reg`-Dumps, `0` `.vdf`-Session-Dateien) und enthält alle Bausteine für Cloning, Betrieb, Weiterentwicklung und GitHub Releases.

---

## 1. Enthaltene Ordnerstruktur

| Ordner / Datei | Inhalt |
|:---------------|:-------|
| `cfg/` | Vollständige CS2 Source-2 Config-Engine (`92` Dateien, inkl. `user_alt_crosshairs.cfg`) |
| `desktop-app/` | Electron Desktop Suite (`main.js`, `renderer/index.html`, `renderer/gamemode.html`, `scripts/leeterm-server.js`) |
| `tablet-companion/` | LAN-Companion (`:1337`, `index.html`, `gamemode.html`, `taktik.html`, `vendor/`) |
| `startup/` | PowerShell Boot-/Restore-Skripte + `GameFeeling_Backup_Restore.bat` |
| `skills/` | Alle 11 bereinigten Fach-Skills (`SKILL.md` + Hilfsskripte) |
| `docs/` | 16-Frame Master Presentation (HTML + Dunkel/Hell-PDF), Handbücher, Pläne `v008`–`v013`, Walkthroughs & Tasks |
| `00_START_HIER_WEITERGABE.md` | Zentraler Einstiegs-Index für schnelle Übergabe |
| `STRESS_TEST_R14_CFG.ps1` | Automatisierter CFG-Simulator & Static-Audit |
| `VERIFY_REPO_INTEGRITY.py` | Integritäts-, Secret-, Größen- & Naming-Prüfung vor jedem Push |

---

## 2. Vor jedem Upload prüfen

```powershell
python VERIFY_REPO_INTEGRITY.py
powershell -ExecutionPolicy Bypass -File .\STRESS_TEST_R14_CFG.ps1
```

Erwartung: `REPO_INTEGRITY_PASS` (`0` Secrets, `0` private Dateien, `0` Dateien > 95 MB).

---

## 3. Git-Push & GitHub Release erstellen

```powershell
git add -A
git commit -m "feat(r14): v1.33.7.013-beta complete repo upload"
git tag v1.33.7.013-beta
git push origin main --tags

gh release create v1.33.7.013-beta `
  docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.pdf `
  docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013_HELL.pdf `
  --title "LΞΞ7ΞÐ™ R14 PRO v1.33.7.013[beta]" `
  --notes "5+7 Crosshairs, CS2 46C+CSGO Sharecode-Decoder, Startparam Hover-Popups, 16-Frame Master Presentation."
```

## 4. Manuelle Alternativ-Freigabe (Google Drive)

Den bereinigten Gesamtordner lokal unter `Dokumente\CS\Neuer Ordner (4)\` bzw. `Google Drive\LEETED_R14_WEITERGABE_v1.33.7.013\` hochladen und über **Rechtsklick → Freigeben → Jeder mit dem Link → Betrachter (nur Lesen & Download)** teilen.
