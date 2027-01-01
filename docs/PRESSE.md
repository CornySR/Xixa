# Xixa - The Endless Descent

**Living Dungeons · v0.2.0-dev.12** ist eine interne Entwicklungsfassung. Die Spielaufnahmen zeigen Pixelblut und schnelle Lichteffekte.

## Spielpaket

1. [Xixa-dev12.zip](../builds/Xixa-dev12.zip) herunterladen und entpacken.
2. Im entpackten Ordner mit einer vorhandenen Godot-4.8-Laufzeit starten.

```sh
godot --main-pack Xixa-dev12.pck
```

Der Name des Godot-Befehls hängt von der Installation ab. Die Engine selbst ist im ZIP nicht enthalten. Unter Linux lässt sich der [Quellstand auch über den Projektstarter ausführen](../README.md#starten).

Die Spieldaten stammen aus Commit `2f61f1e`. Das Paket und das Quellprojekt verwenden dasselbe lokale Benutzerprofil. Das ZIP enthält außerdem die Startanleitung und die Lizenz von Noto Serif.

SHA-256 des ZIP-Archivs

```text
3141433f1cd62f3a8296a20f5c7c3402684de6bf17e8d2fce6ffdbb31cbc5f22
```

## Pressematerial

[Deutsches Presseblatt als PDF](media/Xixa-Presseblatt-DE.pdf) · [Bearbeitbarer Pressetext](media/Pressetexte-DE.txt) · [Titelbild in 1280 × 640](media/living-dungeons.png)

### Die Blutkathedrale

Schon auf der ersten Ebene eines großen Dungeons rücken nach den ersten 48 Gegnern weitere 32 nach. Goldene Runen zeigen an, wo die nächste Gruppe ankommt.

![Die Doppelflinte feuert im roten Mittelschiff der Blutkathedrale.](media/blutkathedrale.png)

### Die verfluchte Truhe

Nach sechs regulären Abschüssen führt die goldene Raute zum Altar. Wer die Herausforderung der Truhe annimmt, muss 45 Sekunden überleben und anschließend die verbliebenen Feinde besiegen.

![Am Altar erscheint die Aufforderung, 45 Sekunden zu überleben.](media/verfluchte-truhe.png)

## Herkunft und Prüfung

- Die [Grafikdokumentation](ASSETS.md) beschreibt das Titelmotiv, die Wortmarke, die Spielgrafiken und die offenen Freigaben. Die vollständigen Social-Media-Dateien mit den Videos liegen getrennt vom Quellcode.
- Das PCK wurde mit Godot 4.8 aus einem sauberen Export von `2f61f1e` erstellt. Die Tests und die Dokumentation sind vom Paket ausgeschlossen. Das entpackte PCK wurde unter Linux aus einem separaten Ordner mit einem isolierten Benutzerprofil gestartet und byteweise mit dem Export verglichen.
- Die Szenen wurden mit automatisierten Eingaben aufgenommen. Die Blutkathedrale stammt aus dem PCK. Die Aufnahme am Altar zeigt eine vorbereitete Ereignisszene desselben Entwicklungsstands.
