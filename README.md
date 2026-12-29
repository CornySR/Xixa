# Xixa: The Endless Descent

*Descend. Discover. Evolve.*

**v0.2.0-dev.2 · Endlosabstieg** auf dem Zweig `prototype/retro-3d`. Wähle **Abstieg beginnen**, besiege alle Gegner und betritt das türkis leuchtende Portal. Dort wählst du einen von drei Segen für deinen weiteren Abstieg. Jede dritte Ebene führt zum Blutthron.

Die Doppelflinte trifft aus kurzer Distanz besonders hart. Die Kriegsaxt kann mehrere Gegner in einem Schwung treffen und Schilde aufbrechen. Weiche Feuerkugeln seitlich aus und überspringe die markierten Bodenschläge. In den Seitengängen liegen Heiltränke und Patronen.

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
| Nachladen | R oder automatisch nach dem zweiten Schuss. Bei leerer Reserve und leeren Läufen wechselt der Krieger zur Axt. |
| Segen am Portal wählen | 1, 2 oder 3, Mausklick oder Pfeiltasten und Enter |
| Pause und Maus freigeben | Esc öffnet die Pause mit Übersicht, Speichern und Neustart. Im Ergebnisbildschirm führt Esc zum Hauptmenü. |

## Ebenen und Speicherpunkt

Nach Siegelgruft und Frostgang wartet der Blutregent. Ab Ebene 4 wechseln die Wege durch vier Raumvorlagen und es kommt jeweils ein Fluch hinzu. Bei der Auswahl siehst du vorab, was auf dich zukommt. Du erhältst bis zu 25 Leben zurück und nimmst mindestens zehn Patronen mit. Die zehn Segen umfassen sieben stapelbare Verbesserungen sowie Heilung, Patronenvorrat und Schutz vor dem nächsten Fluch.

Mit **Esc → Ebenenstart speichern** sicherst du den Zustand beim Betreten der aktuellen Ebene. **Fortsetzen** im Hauptmenü stellt diesen Einstieg mit den damaligen Lebenspunkten, Waffen, Vorräten und Segen wieder her. Kämpfe auf der laufenden Ebene beginnen von vorn. Es gibt einen manuellen Speicherplatz unter `user://descent.v1.json`. Zum Ersetzen musst du erneut bestätigen. Ein neuer Versuch oder eine Niederlage lässt den gespeicherten Stand unverändert.

Haven, Erfahrungspunkte, dauerhafte Beute und weitere Speicherplätze bleiben in Planung. Controller-Unterstützung ist zurückgestellt. Die 2D-Foundation liegt auf `main` im Stand `d90fa4c`.

## Prüfen

```sh
./play.sh --headless --fixed-fps 60 --script res://tests/descent.gd
./play.sh --headless --fixed-fps 60 --script res://tests/depths.gd
./play.sh --headless --fixed-fps 60 --script res://tests/foundation.gd
./play.sh --display-driver x11 --audio-driver Dummy --resolution 1280x720 --script res://tests/profile.gd
```

Die drei Funktionstests prüfen die Waffen und die Bedienung, den Abstieg bis Ebene 4 mit Speicherpunkt und separate spätere Mechaniken sowie die frühere 2D-Kammer. Der Speichertest verwendet einen eigenen temporären Dateinamen. Das vierte Kommando öffnet ein X11-Fenster und misst 240 Bildabstände in einer Bossarena mit zusätzlichen Blut- und Trümmereffekten.

## Projekt

- [Game Design Document](docs/GDD.md)
- [Technische Architektur und Projektstruktur](docs/ARCHITECTURE.md)
- [Umsetzung, Teststand und Risiken](docs/DELIVERY.md)
- [Grafik und Schriftlizenzen](docs/ASSETS.md)
- [Roadmap](ROADMAP.md)
- [Changelog](CHANGELOG.md)

Zielplattformen sind Linux, Windows, macOS, Steam Deck und MSI Claw mit Bazzite. Android bleibt eine spätere Option. Für den eigenen Quellcode ist MIT vorgesehen. Eine Veröffentlichung erfordert ausdrückliche Zustimmung.
