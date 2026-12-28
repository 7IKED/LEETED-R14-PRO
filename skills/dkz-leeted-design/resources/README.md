# DkZ_LEETED

Das Design-System der LEETED-Tools: schwarzer Kontrollraum, ein Signal in Neonrot (in Matrix Neon-Lime), weiße Schrift, feine Ränder, ein wenig Glas und ein wenig 3D. **LEETED™ | Eine DkZ™ Entwicklung.**

DkZ_LEETED ist die Vorlage für den **LEETED Config Manager** (Web und Desktop), die vier Gadgets **MouseFix**, **Netcode**, **ServerPicker** und **ServerPicker Smart**, die **Handbuch-Ansicht**, Präsentationen und alle künftigen DkZ_LEETED-Tools.

## Quellen

Gebaut aus dem Code, nicht nachempfunden:

- LEETED Config Manager v1.01.1_11: Stil-Block und Tokens in `leeted-config-manager.html`, Erweiterungen `css10.css` (Live-Übersicht, Skript-Builder, Vorschlag, Handbuch) und `css11.css` (Matrix neu).
- LEETED Gadgets: `core/base.css` und `core/fx.js` (3D-Logo, Ringanzeigen, Sound-Synthese, Vorschlags-Dialog).
- Schriften Archivo und JetBrains Mono (SIL Open Font License) als WOFF2 aus der Handbuch-Vorlage.

## Drei Modi

| Modus | Fläche | Text | Akzent | Glow |
|---|---|---|---|---|
| **Dunkel** (Standard) | `bg` #060608, `surface-1` #0e0e10 | `fg-1` #f6f6f7 | Neonrot #fa1e4e | `0 0 18px` Neonrot 50 % |
| **Hell** | `bg` #f6f6f7, `surface-1` #ffffff | `fg-1` #0e0e10 | Neonrot bleibt; als Textfarbe `accent-ink` #c80a36 | schwächer |
| **Matrix** | genau wie Dunkel | genau wie Dunkel | **Neon-Lime #b6ff00**, Hover #d4ff4d | `0 0 22px rgba(182,255,0,.75), 0 0 4px rgba(230,255,90,.9)` |

Matrix ist nicht mehr ganz grün: Flächen und Schrift bleiben schwarz und weiß wie im Dunkel. Nur wo Dunkel Neonrot zeigt, leuchtet Neon-Lime, ein Grün mit Gelbstich, extrem intensiv. Den Akzent als RGB trägt die Variable `--acc-rgb` (250,30,78 oder 182,255,0), damit transparente Akzentflächen (`rgba(var(--acc-rgb), .12)`) automatisch mitwechseln.

Die **Ampel** bleibt in allen Modi farbig: grün `ok` #00d084, gelb `warn` #ffb800, rot `err` #ff3b5c, blau `info` #55acee. Pink `pink` #ec4899 ist die Sekundärfarbe. Im Hell nutzen die Ampelfarben dunklere Stufen für Kontrast auf Weiß.

## Inhalt und Sprache

- **Deutsch zuerst, Englisch vollständig.** Jeder sichtbare Text, jedes Info-Popover und jede Guide-Karte gibt es in beiden Sprachen; Umschalter **DE · EN** oben rechts.
- **Du-Form**, kurze Sätze unter 25 Wörtern. Bedienelemente heißen so, wie sie im Programm stehen: **Übernehmen**, **Neu messen**.
- **Versalien per CSS** für Knöpfe, Tabs, Titel und Etiketten; im Code normal geschrieben, damit die Übersetzung und Screenreader stimmen.
- **Etiketten** in Mono-Versalien mit weiter Sperrung, technische mit `//` davor: „// LEETED KOMMANDOZENTRALE“.
- **Codes sind Inhalt**: Versionen `v1.01.1_11`, Befehle `bind "j" "leet_sens"`, Dateien `autoexec.cfg` stehen in Mono.
- **Fehler** nennen Tatsache und nächsten Schritt: „Notepad++ nicht geöffnet · Pfad unter Einstellungen prüfen.“ Keine Entschuldigung.
- **Keine Emoji.** Zeichen als Glyphen: `→` Weg, `·` Trenner, `✓` erledigt, `×` schließen, `◆` Laufschrift.
- **Marke** immer: „LEETED™ | Eine DkZ™ Entwicklung.“ Quellcode-Verweis: github.com/L-T-D-1337/LEETED-Config-Manager.

## Visuelle Grundlagen

- **Farbe:** ein Akzent (`accent`) als Signal, nicht als Tapete: Primärknopf, Aktiv-Zustand, Laufschrift-Linie, höchstens etwa 10 % pro Ansicht. Status nur über die Ampel-Tokens.
- **Schrift:** Archivo variabel. Display mit Breite 125 % (`font-stretch`), 800–900, Versalien, Zeilenhöhe 0,95–1,05 (`display-xl`, `display-l`, `display-m`). Text 14px/1,55 (`body`). Knöpfe 12,5px fett, Breite 112 %, Sperrung .06em (`button`). Mono JetBrains Mono für Etiketten (`eyebrow` 11px, `label` 10,5px) und Code (`code` 12,5px).
- **Ränder:** fein, 1px, als `inset box-shadow` (`border-1` überall, `border-2` an Bedienelementen), damit die Chamfer-Ecken sauber bleiben. Hover auf Karten: `accent-line`.
- **Form:** fast eckig (`radius-0`). Die Signatur sind **Chamfer-Ecken**: oben links und unten rechts abgeschnitten, `cut` 10px für Dialoge und große Karten, `cut-s` 6px für Knöpfe, Kacheln, Toasts und Knoten. Rund (`radius-dot`) nur LEDs und Anschlüsse.
- **Glas:** `glass` mit 10–12px Blur für Kopfleiste, Laufschrift, Knoten, Popover; `scrim` mit 8px Blur hinter Dialogen und dem Guide-Spotlight.
- **3D, dezent:** Kacheln und Ringanzeigen neigen sich beim Hover (`perspective` + `rotateX` 4–6°, 2px hoch); Knöpfe drücken beim Klick 1px nach unten; das Logo dreht sich um die Y-Achse.
- **Glow** nur für aktiv, live oder Hover des Primärknopfs (`glow`) und für Ampel-LEDs (`led-ok`, `led-warn`, `led-err`). Nie auf statischer Deko.
- **Knopf-Effekt:** Sheen, ein heller Lichtstreif, der beim Hover einmal über den Knopf läuft.
- **Ampel:** grün ruhig, gelb blinkt im 1,2-s-Puls, rot schneller (0,8 s). Immer mit Wort daneben, nie nur Farbe.
- **Bewegung:** schnell, ohne Federn: 90 ms Farbwechsel (`t-swap`), 160 ms Glow und Neigung (`t-glow`), 320 ms Overlays (`t-overlay`). `prefers-reduced-motion` stoppt Logo, Puls, Laufschrift und Neigung.
- **Hintergrund:** flach schwarz; Hero und Knoten-Fläche dürfen das technische Raster (`grid`, 22px) tragen.
- **Texte passen in ihre Felder:** Titel in Kacheln und Knöpfen kürzen mit Auslassungspunkten, Beschreibungen brechen um (`overflow-wrap:anywhere`), Flex- und Grid-Kinder mit Fließtext bekommen `min-width:0`. Kein Text läuft aus seinem Feld.

## Hilfe im Programm

- **Info-Popover** („i“) an jedem Bedienelement, dessen Wirkung nicht sofort klar ist, auch an **S · M · L**. Inhalt: Titel, ein bis drei Sätze, Querverweis „→ Handbuch · Kapitel NN“.
- **Guides:** jede Ansicht hat eine geführte Tour (Spotlight, „Schritt n / m“, Zurück · Weiter · Beenden).
- **Handbuch-Querverweise** führen direkt zum passenden Kapitel in **Lernen → Handbuch**.

## Sound

Die Klangsignatur ist ein synthetischer, gedämpfter Schuss im Stil einer M4A1-S mit Schalldämpfer: leise, dumpf, mit Verschluss-Klick. Keine Aufnahmen aus dem Spiel.

| Ereignis | Klang |
|---|---|
| Schritt fertig | ein Schuss |
| Runde fertig | Doppelschuss |
| Frage, Vorschlag, Dialog | leiser Einzelschuss |
| Klick, Umschalten | nur der Verschluss |
| Fehler | zwei langsame Schüsse |

Ton nur nach einer Nutzeraktion, immer abschaltbar. Code: `DkZLeeted.sfx(type)` im Bundle und `assets/Snippets/sound-m4a1s.js`.

## Ikonografie

Die Tools nutzen schlichte Strich-Icons (1,75px, `currentColor`), `fg-3` in Ruhe, `fg-1` beim Hover, `accent-ink` nur aktiv. Das System liefert keinen eigenen Icon-Satz. Das einzige Markenzeichen ist das **LEETED-Emblem**: Hexagon mit innerem Hexagon, einem „L“ und einem Fadenkreuz, Verlauf `accent` → `pink` → `info`, Fadenkreuz in `ok`. Es liegt als Inline-SVG mit Token-Farben im Bundle (`DkZLeeted.logoSVG`, Komponente **Logo3D**), übernommen aus `core/fx.js` der Gadgets. Ein weiteres Logo gibt es nicht; nichts dazuerfinden.

## Komponenten

Alle Komponenten sind Vanilla HTML und CSS (`components/bundle.css`), kleine Helfer liegen unter `window.DkZLeeted` (`components/bundle.js`): `gauge`, `animateGauges`, `sfx`, `bindInfo`, `toast`, `logoSVG`.

| Komponente | Wofür |
|---|---|
| Button | primär, sekundär, ghost; Sheen, Druck |
| Segment | S · M · L, Raster · Liste |
| Tile | Kacheln S, M, L mit 3D-Hover und Ampel-LED |
| Gauge | SVG-Ringanzeige |
| Ampel | LED ruhig oder blinkend, Ampel-Chip |
| InfoPopover | „i“ mit Handbuch-Querverweis |
| GuideSpotlight | geführte Tour |
| ProposalDialog | Vorschlagsmodus, Vorher → Nachher |
| Toast | Rückmeldung |
| ScriptNode | Knoten des Skript-Builders |
| EditorLine | Editor-Zeilen mit Vorhersage |
| LangSwitch, ThemeSwitch | DE · EN, Dunkel · Hell · Matrix |
| Logo3D | drehendes Emblem mit Wortzeichen |
| Ticker | Laufschrift-Leiste |
| Sound | Klangsignatur zum Anhören |

## Kontrast, offen gekennzeichnet

Werte aus der Quelle, die 4,5:1 knapp verfehlen, bleiben unverändert und sind hier markiert:

- `fg-muted` im Dunkel: 4,3:1 auf `bg`, 4,1:1 auf `surface-1`. Nur für Mono-Etiketten in Versalien und Platzhalter; Fließtext nutzt `fg-3` (6,9:1).
- `on-accent` im Hell: Weiß auf Neonrot 3,9:1. Primärknöpfe sind deshalb immer fett und mindestens 12,5px.
- `ok` im Hell: 4,4:1 auf Weiß, nur mit Wort oder Symbol daneben.
