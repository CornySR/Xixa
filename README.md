# Xixa: The Endless Descent

*Descend. Discover. Evolve.*

**v0.2.0-dev · Retro-3D-Prototyp** auf dem Zweig `prototype/retro-3d`. Wähle **Abstieg beginnen**, besiege acht Skelettwächter in zwei verbundenen Gewölben und betritt das türkis leuchtende Portal am Ende der Katakombe.

Die Doppelflinte hat zwei Läufe. Aus kurzer Distanz treffen mehr Schrotkugeln. Die Kriegsaxt kann mehrere Gegner in einem Schwung treffen und einen bevorstehenden Hieb unterbrechen. Halte in den Seitengängen Ausschau nach Heiltränken und Patronen.

## Starten

Öffne [project.godot](project.godot) in Godot 4.8 und starte mit **F5**. Unter Linux kannst du im Projektordner auch direkt den Starter verwenden.

```sh
./play.sh
```

Der Starter nutzt das bereits installierte Godot 4. Er erkennt die lokale Godot-4-Snap-Datei mit ihrer mitgelieferten Laufzeit sowie die Befehle `godot4` und `godot`. Bei fehlenden Importdateien verarbeitet Godot Grafiken, Schrift und Klänge. Der Importcache liegt unter `.godot/`. Das Spiel läuft offline mit GDScript und dem Compatibility-Renderer.

| Aktion | Eingabe |
| --- | --- |
| Menü bedienen | Pfeiltasten und Enter oder Mausklick |
| Krieger bewegen | WASD oder Pfeiltasten, auch diagonal |
| Umsehen und zielen | Maus |
| Sprinten und springen | Umschalt halten und Leertaste drücken |
| Angreifen | Linke Maustaste, für wiederholte Angriffe halten |
| Kriegsaxt / Doppelflinte | 1 / 2 oder Mausrad |
| Nachladen | R oder automatisch nach dem zweiten Schuss |
| Pause und Maus freigeben | Esc. Hier kannst du fortsetzen, neu starten oder ins Hauptmenü wechseln. |

Der Prototyp umfasst einen festen Abstieg. Jeder Versuch beginnt mit vollem Leben und frischer Munition. Erfahrungspunkte, die Rückkehr nach Haven und lokale Spielstände sind für den späteren MVP vorgesehen. Controller-Unterstützung ist zurückgestellt. Die 2D-Foundation liegt auf `main` im Stand `d90fa4c`.

## Prüfen

```sh
./play.sh --headless --fixed-fps 60 --script res://tests/descent.gd
./play.sh --headless --fixed-fps 60 --script res://tests/foundation.gd
```

Der erste Test startet die Hauptszene und spielt die Katakombe mit simulierten Maus- und Tastatureingaben je einmal mit Axt und Flinte durch. Der zweite Test prüft die frühere 2D-Kammer separat. Die Ausgabe nennt die Zahl der Prüfungen und Fehler. Bei einer fehlgeschlagenen Prüfung endet der Prozess mit Fehlercode 1.

## Projekt

- [Game Design Document](docs/GDD.md)
- [Technische Architektur und Projektstruktur](docs/ARCHITECTURE.md)
- [Umsetzung, Teststand und Risiken](docs/DELIVERY.md)
- [Grafik und Schriftlizenzen](docs/ASSETS.md)
- [Roadmap](ROADMAP.md)
- [Changelog](CHANGELOG.md)

Zielplattformen sind Linux, Windows, macOS, Steam Deck und MSI Claw mit Bazzite. Android bleibt eine spätere Option. Für den eigenen Quellcode ist MIT vorgesehen. Eine Veröffentlichung erfordert ausdrückliche Zustimmung.
