# Design – Bedrock QuickConnect
Stand: 12.12.2026 · Gilt für iOS UND Android gleich.

## Stimmung
Moderne, ruhige App mit Minecraft-Akzenten (Daniels Wahl: „modern mit Akzenten“, keine volle Blockwelt).
Szene: abends im Wohnzimmer neben der Xbox, Handy in der Hand → Dunkel ist Standard, Hell bleibt wählbar.
Minecraft zeigt sich nur in: Pixelschrift, Grasblock-Grafiken, Block-Knopf mit Kanten. Keine Original-Assets oder -Schrift von Minecraft.

## Farben (→ lib/theme/colors.dart)
- Neutral: Schiefer-Töne `ground` / `surface` / `raised` / `line`, leicht grün getönt.
- Akzent: Gras (`grass`, `grassEdge`, `grassLight`) für Auswahl, Hauptknopf, „verbunden“.
- Bedeutungsfarben: Gold = warten/Übergang, Redstone = Fehler und Stopp. Erde nur in Pixelgrafiken.
- Zugriff im Code: `context.colors`. Nie Farben hart in Widgets schreiben.

## Typografie (→ lib/theme/typography.dart)
- Pixelify Sans (OFL, `assets/fonts/`) nur für App-Titel, Abschnittstitel, Knöpfe, Statuszeile, Tabs.
- Fließtext, Servernamen, Adressen: Systemschrift. Adressen/Log mit gleich breiten Ziffern (`AppType.data`).

## Abstände & Radien (→ lib/theme/spacing.dart)
- 4er-Raster (`Space`), Seitenrand 18, max. Breite 640.
- Kantig: Radius 4 (Knöpfe, Felder), 6 (Karten), 8 (Dialoge).

## Komponenten
- `BlockButton` (lib/widgets/block_button.dart): Hauptknopf, helle Oberkante, 4 px dunkle Unterkante, sinkt beim Drücken ein, Haptik. Grün = starten, Redstone = stoppen, Ladezustand = Pixel-Loader.
- Verbindungskarte (main.dart `connectionCard`): Graskante oben, Status mit Pixelpunkt/Loader, gewählter Server groß, Xbox-Schritte als Kette.
- Server-Kachel (`serverTile`): Symbolfeld mit Grasblock oder eigenem Symbol, klares Auswahlkästchen rechts, „STANDARD“-Marke.
- Pixelgrafiken (lib/widgets/pixel_art.dart): `GrassBlockIcon`, `GrassEdge`, `PixelLoader`, `PixelDot`.
- Material-Bausteine (Dialoge, Sheets, Felder, Schalter, Tabs) werden nur über lib/theme/theme.dart gestylt.

## Do / Don't
- Do: eine Akzentfarbe, Pixel nur als Akzent, klare Auswahl, große Tippflächen (≥ 44 px).
- Don't: Pixelschrift für Fließtext, Glüheffekte, harte Versatzschatten, Emoji als Icons, Material-Standardoptik.
