# Xixa: The Endless Descent

*Descend. Discover. Evolve.*

**v0.1.0 Foundation** ist der erste spielbare Stand dieses Offline-Action-RPGs. Erkunde als Krieger die Siegelkammer unter Xixa Haven. Betritt die drei goldenen Siegel in beliebiger Reihenfolge. Jedes aktivierte Siegel leuchtet türkis. Der Zähler bestätigt den Abschluss. Beim nächsten Abstieg beginnt die Erkundung von vorn.

## Starten

Öffne [project.godot](project.godot) in Godot 4.8 und starte mit **F5**. Unter Linux kannst du im Projektordner auch direkt den Starter verwenden.

```sh
./play.sh
```

Der Starter nutzt das bereits installierte Godot 4. Er erkennt die lokale Godot-4-Snap-Datei mit ihrer mitgelieferten Laufzeit sowie die Befehle `godot4` und `godot`. Beim ersten Start importiert Godot die Grafiken und die Schrift. Der Importcache liegt unter `.godot/`. Das Spiel läuft offline mit GDScript und dem Compatibility-Renderer.

| Aktion | Eingabe |
| --- | --- |
| Menü bedienen | Pfeiltasten und Enter oder Mausklick |
| Krieger bewegen | WASD oder Pfeiltasten, auch diagonal |
| Siegel aktivieren | Mit dem Krieger betreten |
| Zurück zum Hauptmenü | Esc oder „Hauptmenü“ anklicken |

Für v0.2.0 sind Kampf, ein erster Gegner, Erfahrungspunkte, ein Fundstück und die Rückkehr nach Haven mit lokalem Spielstand vorgesehen. Controller-Unterstützung ist zurückgestellt.

## Prüfen

```sh
./play.sh --headless --fixed-fps 60 --script res://tests/foundation.gd
```

Der Test startet die Hauptszene, sendet Tastatur- und Mausereignisse und durchläuft die Kammer im Physiktakt. Die Ausgabe nennt die Zahl der Prüfungen und Fehler. Bei einer fehlgeschlagenen Prüfung endet der Prozess mit Fehlercode 1.

## Projekt

- [Game Design Document](docs/GDD.md)
- [Technische Architektur und Projektstruktur](docs/ARCHITECTURE.md)
- [Umsetzung, Teststand und Risiken](docs/DELIVERY.md)
- [Grafik und Schriftlizenzen](docs/ASSETS.md)
- [Roadmap](ROADMAP.md)
- [Changelog](CHANGELOG.md)

Zielplattformen sind Linux, Windows, macOS, Steam Deck und MSI Claw mit Bazzite. Android bleibt eine spätere Option. Für den eigenen Quellcode ist MIT vorgesehen. Eine Veröffentlichung erfordert ausdrückliche Zustimmung.
