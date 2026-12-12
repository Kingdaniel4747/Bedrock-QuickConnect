# Bedrock QuickConnect

## Brain
Globale Regeln & Skill-Kompass: Dokumente\brain\AGENTS.md (zuerst lesen)
Projektkarte: Dokumente\brain\projects\Bedrock QuickConnect.md

## Dieses Projekt
- Stand & nächste Schritte: STATUS.md
- Features: docs/features.md
- Entscheidungen: docs/entscheidungen.md
- Design (nur bei UI): DESIGN.md
- Protokoll, Ablauf und Teststand im Detail: TECHNIK.md

## Architektur
- `lib/`: Flutter-Oberfläche und Favoriten
- `lib/theme/`: Farben, Schrift, Abstände, Material-Theme (einzige Quelle für Stilwerte)
- `lib/widgets/`: Block-Knopf und Pixelgrafiken
- `android/app/src/main/java/de/quickconnect/app/`: Vordergrunddienst, Update-Hinweis, Brücke zu Flutter
- `engine/`: Go-Netzwerkteil (LAN-Erkennung, Bedrock-Transfer)
- `engine/third_party/`: angepasste Fremdbibliotheken, Änderungen in TECHNIK.md

## Befehle
- Starten: flutter run · Prüfen: flutter analyze · Tests: flutter test
- Netzwerkteil testen: im Ordner `engine`: go test ./lan

## Achtung
- Ein Push auf den Standard-Branch baut und veröffentlicht sofort ein neues Release (APK).
