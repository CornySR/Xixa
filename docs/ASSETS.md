# Grafik, Ton und Schrift

## Spielseite und Pressekit

Die Spielseite verwendet das Titelmotiv aus dem Menü, die Pixelwortmarke und das Wappen aus [assets/ui](../assets/ui/). Bilder und Video zeigen den Entwicklungsstand v0.2.0-dev.12. Die Kampfszenen wurden mit automatisierten Eingaben in Godot aufgenommen und mit dem Spielton geschnitten. Es wurde keine externe Musik hinzugefügt. Die Seite bindet Noto Serif lokal mit der [Original-Lizenz](media/OFL.txt) ein.

Für den Quellcode, die eigenen Grafiken und den Spielton wurde bisher keine offene Lizenz festgelegt. Die Veröffentlichung als Entwicklungsfassung trifft keine Lizenzentscheidung für die spätere Vollversion. Das Titelbild wurde für Xixa mit ImageGen erstellt. Die Herkunft der übrigen Inhalte ist unten nach Entwicklungsstand dokumentiert.

## v0.2.0-dev.12

Die neuen Pixelgrafiken unter [assets/crypt](../assets/crypt/) sind eigene Zeichnungen aus geometrischen Formen. Die Bögen `gold_runner.png`, `infernal_rift.png` und `rift_lord.png` enthalten je sechs Bilder à 84 × 108 Pixel. Die sechs Symbole in `rituals.png` werden am Altar und im HUD verwendet. Die sechs Phasen in `breach.png` zeigen die Ankunftsrunen über den Bodenmarkierungen. `breach.wav` ist ein eigens synthetisiertes Warnsignal aus abklingenden Tönen und einem Rauschimpuls in Mono mit 22.050 Hz und 16 Bit.

## v0.2.0-dev.11.1

Der eigene Bogen `bastion_broken.png` zeigt die Schildwacht mit rot glühendem Bruststein in sechs Posen zu je 84 × 108 Pixeln. Das Spiel tauscht beim Schildbruch nur den Animationsbogen aus. Die Hülsen und der Impuls der Seelenlanze entstehen direkt im HUD.

Die Schussklänge `blast.wav`, `riveter.wav`, `lance.wav` und `launcher.wav` sowie `breech.wav` (Flinte nachladen), `hit.wav` (Treffer), `deflect.wav` (Schild) und `shatter.wav` (Schildbruch) sind eigene Synthesen aus kurzen Rauschimpulsen, Tonhöhenverläufen und ausklingenden Obertönen. Alle liegen unter [assets/crypt](../assets/crypt/) in Mono mit 22.050 Hz und 16 Bit. Für tödliche Treffer kommt weiterhin `crunch.wav` zum Einsatz.

## v0.2.0-dev.11

In [assets/crypt](../assets/crypt/) liegen neun neue eigene Animationsbögen mit je sechs Bildern à 84 × 108 Pixel. Die drei Gebiete besitzen jeweils eine Mauertextur, einen Boden und ein Motiv für Karteikarte und Wände. Orgelpfeifen, Ranken und Knochenpalisaden ergänzen die Räume. Das Pixelmuster der Dreifachen Krone steht in [stations.gd](../scripts/haven/stations.gd). Keine neuen Fremdassets.

## v0.2.0-dev.10

Die zwölf neuen Gegnerbögen in [assets/crypt](../assets/crypt/) bestehen aus eigenen Pixelzeichnungen mit sechs Bildern à 84 × 108 Pixel. Hinzu kommen `bile` für die Giftwolke, `bonewall` für die Knochenwand und `ember_eyes` für die Tarnung. [stations.gd](../scripts/haven/stations.gd) enthält das neue Pixelmuster der Trophäe Meisterjäger. Keine neuen Fremdassets.

## v0.2.0-dev.7

[stations.gd](../scripts/haven/stations.gd) enthält die eigenen Pixelmuster der acht Stationszeichen, des Händlers und der Auszeichnungen. Für den Kronenbrecher wird die bestehende Elitekrone verwendet. [hall.gd](../scripts/haven/hall.gd) erzeugt die Buntglasfenster, Gewölbe, Intarsien und Möbel. Die Halle verwendet vorhandene Mauer-, Wappen-, Boden-, Waffen- und Flammentexturen. Die Bestiariumsansicht zeigt die erste Pose der jeweiligen Gegneranimation. Für Rückkehr und Herstellung erklingt das vorhandene Signal `chime.wav`. Keine neuen externen Medien.

## v0.2.0-dev.6

[elite.gd](../scripts/crypt/elite.gd) erzeugt aus einem eigenen 15 × 10 Pixel großen Muster eine gemeinsame Kronentextur. Gold, Violett und Rot kennzeichnen die drei Fähigkeiten. Schlüsselauswahl und Arena verwenden die drei vorhandenen Dungeonwappen. Die Bossangriffe verwenden die bestehenden Runen-, Leucht- und Geschosstexturen. Die Dekoration am Eingang kombiniert vorhandene Schädel und Blutflecken mit prozeduralen Knochensplittern. Es kamen keine externen Grafiken, Schriften oder Klänge hinzu.

## v0.2.0-dev.5

Das [Arsenal](../scripts/ui/workshop.gd) zeichnet fünf neue Pixelsymbole und nutzt die vorhandenen Waffentexturen und das Leuchten aus Xixa. [weapon_art.gd](../scripts/ui/weapon_art.gd) ergänzt die legendären Varianten in der Vorschau und im Kampf um farbige Gravuren und Einlagen. Die Effekte für Treffer, Blitze, Explosionen und seltene Funde verwenden vorhandene Spielressourcen. Keine neuen Fremdassets.

## v0.2.0-dev.4

Der [Symbolbogen für Talente](../assets/ui/talents.png) enthält 24 für Xixa gezeichnete Pixelmotive mit jeweils 32 × 32 Pixeln. Die vier Reihen stehen für die vier Pfade. Rahmen, Verbindungslinien und Häkchen zeichnet Godot. Die Geisterbegleiter nutzen die bestehenden Animationsbögen des jeweils besiegten Gegners. Für dieses Update wurden keine neuen Fremdassets verwendet.

## v0.2.0-dev.3

Die neuen [Spielgrafiken und Effekte](../assets/crypt/) wurden aus eigenen Pixelzeichnungen und prozeduralen Farbmustern für Xixa aufgebaut.

- Die sechs Animationsbögen `weaver`, `bomber`, `hunter`, `maw`, `wisp` und `prism` verwenden jeweils sechs Bilder à 84 × 108 Pixel.
- Die Waffenansichten `riveter`, `lance` und `launcher` nutzen je 260 × 194 Pixel. `ember` ist das Geschoss des Glutwerfers. Die drei Schussklänge und `detonation.wav` wurden aus Tönen und Rauschen synthetisiert.
- Die neuen Wandtexturen und Ornamente heißen `garden`, `foundry` und `vault` mit jeweils zugehöriger `_crest`-Grafik. `caps`, `moss`, `library` und `furnace` ergänzen die Räume.

Es kamen keine neuen Fremdassets hinzu. Die Freigabe zur Veröffentlichung bleibt offen.

## v0.2.0-dev.2

Die neuen [Pixelgrafiken](../assets/crypt/) wurden für Xixa aus eigenen geometrischen Formen und Farbpaletten erzeugt. Die sieben Spritebögen `hound`, `cantor`, `oracle`, `crusher`, `bastion`, `harpy` und `regent` enthalten jeweils sechs Bilder à 84 × 108 Pixel. Hinzu kommen `bolt` und `warning` für Feuerkugeln und Bodenwarnungen sowie `frost` und `shards` für die Kristallgruppen. Für diese Ergänzungen wurden keine externen Grafiken verwendet. Die Freigabe zur Veröffentlichung steht aus.

## v0.2.0-dev

Die [3D-Spielgrafiken und Klänge](../assets/crypt/) wurden eigens für Xixa erzeugt. Waffen, Skelettanimation, Körperteile, Gegenstände, Portal, Banner und Mauerwerk sind aus Pixelgeometrie, Farbpaletten und prozeduralen Texturdetails aufgebaut. Die 3D-Kammer verwendet außerdem die Flamme und den Lichtschein der Foundation. Das Menü übernimmt Titelmotiv, Wappen, Rahmen und Noto Serif aus v0.1.0.

Die sechs WAV-Dateien für Schuss, Axtschwung, Nachladen, Treffer, Verletzung und Fund wurden aus Tönen und Rauschen synthetisiert. Die Lizenzentscheidung für die neuen Projektgrafiken und Klänge ist vor der Veröffentlichung offen.

## v0.1.0 Foundation

| Dateien | Herkunft und Nutzung |
| --- | --- |
| [Titelmotiv](../assets/ui/descent.png) | Mit dem integrierten OpenAI-Bildgenerator ImageGen für Xixa erzeugt. Das Motiv wurde ohne externe Vorlagen erstellt. Der ursprüngliche Prompt steht unten. Die Rechteprüfung für eine Veröffentlichung ist offen. |
| [Wortmarke](../assets/ui/wordmark.png), [Wappen](../assets/ui/crest.png), [Ring](../assets/ui/ring.png), [Menürahmen](../assets/ui/selection.png) | Eigens für Xixa gezeichnete Pixelgrafiken. |
| [Krieger](../assets/actors/warrior.png) und [Raumgrafiken](../assets/world/) | Eigene Pixelgrafiken aus geometrischen Formen, Farbpaletten und prozedural erzeugten Steindetails. Die Sprites und ihre Animationen gehören zum Projekt. |
| [Noto Serif Regular](../assets/ui/NotoSerif-Regular.ttf) | Version 2.004, unverändert aus dem Ubuntu-Paket `fonts-noto-core`. Copyright 2015 Google LLC. Die [SIL Open Font License 1.1](../assets/ui/OFL.txt) muss bei Weitergabe mitgeliefert werden. [Noto-Projekt](https://github.com/googlefonts/noto-fonts) |

Die Freigabe und Lizenzierung der eigenen Grafiken erfolgt vor einer Veröffentlichung separat vom Quellcode. Die Foundation verwendet keine Musik oder Soundeffekte.

## Prompt des Titelmotivs

> Create just the full-bleed title screen background art for an original dark fantasy pixel-art RPG. Wide LANDSCAPE 16:9 horizontal composition. Absolutely NO text, no lettering, no logo, no UI elements. LEFT 43 percent of the frame should be mostly very dark midnight, quiet, empty, the subtly textured near-black silhouette of a cave wall in shadow, reserved for later typography. Make the right 57 percent a breathtaking, detailed scene: a tiny solitary knight in a windswept vermilion red cloak, weathered steel helmet and a sword at their side, seen from behind on a crumbling stone ledge in the lower right third looking into a vast luminous, misty turquoise underground abyss. An ancient narrow stone stairway spirals downward out over the void to a distant ruined gothic arch in the mist. Waterfalls, layers of massive cathedral towers carved into the cavern and a huge broken suspended circular bronze ring with glowing pale gold geometric markings deep in the teal haze high in the right half. Some rich orange torchlight on rocks and scattered embers near the knight. High contrast, readable silhouettes. Dreamlike haunting grandeur and a sense of dizzying vertical scale. Very deliberate handcrafted 16-bit pixel art game key visual with clearly visible sharp square pixel clusters, stair-stepped edges, a restricted palette, exquisite light and shade, atmospheric layers, evocative blue-green fog, no smooth painting or 3D. Keep all important subjects on the RIGHT.
