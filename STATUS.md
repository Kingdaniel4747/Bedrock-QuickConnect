# Status
Stand: 12.12.2026 · App-Version 0.2.1 · Minecraft 1.26.70 (Protokoll 2259)

## Zuletzt gemacht
- 08.11.2026: erster Commit, Release-Workflow und README überarbeitet
- 08.12.2026: Projektdateien für das Brain geordnet (kein Code geändert, keine Tests ausgeführt)
- 12.12.2026: Version 0.2.0 nach main gemergt und veröffentlicht
- 12.12.2026: Xbox-Beitritt brach mit „Door“ ab: App sprach noch 1.26.60. gophertunnel auf 1.26.70 gehoben (TECHNIK.md), Go-Integrationstest grün, Release 0.2.1
- 12.12.2026: Neues Design „modern mit Minecraft-Akzenten“: Theme in lib/theme/, Bausteine in lib/widgets/, Pixelschrift, DESIGN.md gefüllt. `flutter analyze` ohne Fehler (nur 3.50-Hinweis material.dart), 4 Tests grün, im Browser mit Testdaten geprüft (hell/dunkel, leer, Fehler, verbunden)

## Nächste Schritte
- Release 0.2.1 installieren und Xbox-Beitritt mit Minecraft 26.70 testen
- Nach den Minecraft-Updates neu testen

## Release-Hinweise
- Nach jedem Minecraft-Update gophertunnel anheben (Ablauf in TECHNIK.md), sonst bricht der Beitritt ab
- Lokal läuft Flutter 3.50, das CI 3.47.7: pubspec.lock nicht mit lokalem `pub get` committen (CI nutzt `--enforce-lockfile`)

## Offene Probleme
- Neues Design noch nicht auf echtem Android-Gerät geprüft (Emoji-Symbole, Haptik, Schrift)
- Beitritt mit echter Xbox auf 1.26.70 noch nicht bestätigt (nur Loopback-Test)
- Windows-Fehler 122 am Gerät erneut prüfen
