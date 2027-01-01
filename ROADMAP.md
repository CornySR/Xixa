# Roadmap

## Aktuelle Spielupdates

Die folgende Reihenfolge bestimmt die nächsten spielbaren Schritte. Jeder Schritt erhält eigene Funktionstests, einen Eintrag im Changelog und einen lokalen Commit. Die Axt bleibt die einzige Nahkampfwaffe. Weitere Waffen sind Schusswaffen mit eigenständiger Spielweise. Neue Gegner und Pixelanimationen sollen die Updates begleiten.

| Schritt | Inhalt | Stand |
| --- | --- | --- |
| 1 · Character Evolution | XP, Stufen, Talentbaum mit Blutjäger, Waffenmeister, Vernichter und Seelenbinder | Spielbar in v0.2.0-dev.4 |
| 2 · Arsenal | Zufallsbeute, Seltenheiten, Vergleich und Modifikationen für Lauf, Magazin, Munition, Energiekern und legendären Effekt. Vier legendäre Waffenvarianten einschließlich „Der letzte Atemzug“ | Spielbar in v0.2.0-dev.5 |
| 3 · Into the Abyss | Schlüsselsteine mit steigenden Stufen, wechselnde Modifikatoren, Elitegegner und Bossmechaniken. Schnelle Durchläufe können mehr Stufen bringen. Erkundung bleibt ohne Zeitdruck möglich. | Spielbar in v0.2.0-dev.6 |
| 4 · Xixa Haven | Begehbare Zuflucht mit Schmiede, Labor, Händler, Lager, Waffenkammer, Bestiarium und Trophäen | Spielbar in v0.2.0-dev.7 |
| 5 · Dauerfeuer | Größere Gegnergruppen, Abschussserien, mehr Projektile, unbegrenzte Reserven | Spielbar in v0.2.0-dev.8 |
| 6 · Weapon Rebalance | Hitze, Seelenenergie und Glutladungen. Waffenwechsel und direkte Abschüsse helfen beim Aufladen. | Spielbar in v0.2.0-dev.9 |
| 7 · Monster Mayhem | Zwölf neue Gegnertypen mit eigenen Fähigkeiten, Angriffssignalen und animierten Pixelsprites | Spielbar in v0.2.0-dev.10 |
| 8 · Blood & Chaos | Blutkathedrale, Seuchensumpf und Knochenfestung mit eigenen Feinden und Bossen | Spielbar in v0.2.0-dev.11 |
| Zwischenstand · Kampf | Eigener Rückstoß und Klang je Schusswaffe, Sprints, Flankenangriffe, Positionswechsel und Schildbruch | Spielbar in v0.2.0-dev.11.1 |
| 9 · Living Dungeons | Begegnungen abhängig vom Kampftempo, angekündigter Nachschub, Verschnaufpausen und sechs zufällige Ereignisse | Spielbar in v0.2.0-dev.12 |
| 10 · Beyond the Abyss | Höllenschlund, gefrorenes Königreich und die Leere mit handgebauten und prozeduralen Varianten, Geheimnissen und weiteren Gegnern und Bossen | Nächster Schritt · dev.13 |
| 11 · Death Eternal | Getrennte Modi für Roguelite und Hardcore mit Permadeath, Friedhof und Ruhmeshalle. Endlosarena und Boss Rush | Geplant · dev.14 |

### Gegner und Ereignisse

**Monster Mayhem** ergänzt zwölf Gegnerarten in vier Gruppen. Die Verteilung und passende Gegenmaßnahmen stehen im [Spieldesign](docs/GDD.md).

| Gruppe | Fähigkeiten |
| --- | --- |
| Unterstützung | Nekromant belebt einen Gefallenen wieder, Blutpriester übernimmt einen Teil des Schadens eines Verbündeten, Knochenbeschwörer errichtet kurzlebige Wände. |
| Nahkampf | Schattenläufer tarnt sich bis auf seine roten Augen, Fleischkoloss zerfällt in kleinere Gegner, Blutegel springt und saugt Leben ab. |
| Raumkontrolle | Seuchenträger hinterlässt Gas, Kettenwächter zieht den Spieler heran, Bombardier markiert Einschlagstellen. |
| Geschosse und Täuschung | Höllenkanonier feuert Ringe, Knochenwirbler schießt rotierende Salven, Spiegelmagier erzeugt Trugbilder. |

In späteren Gebieten kommen unter anderem ein Portalrufer mit zerstörbaren Portalen, ein Eishexer mit Eisspitzen und ein Weltenverschlinger mit Gravitationssog infrage. Das Zwischenziel sind über 40 Gegnerarten.

**Living Dungeons** reagiert auf Abschussfolgen und erlittene Treffer. Je nach Tiefe erscheinen 80 bis 112 reguläre Gegner sowie zusätzliche Ereignisgegner und Beschwörungen. Das Spiel prüft die Zahl aktiver Feinde vor jeder Ankunft. Die sechs optionalen Herausforderungen sind im [Spieldesign](docs/GDD.md) beschrieben. Für den oberen Bereich des Richtwerts von 80 bis 150 Gegnern pro Ebene bleiben Lesbarkeit und Bildzeit entscheidend.

Weitere Ziele sind unterschiedliche Todesanimationen, abtrennbare Körperteile, Eissplitter, Blutspuren und ein Regler für die Intensität. Die Bildzeit wird bei größeren Kämpfen weiter gemessen. Als langfristige Größenordnung gelten 30–40 Schusswaffen, über 150 Mods, über 60 Gegnertypen, über 30 Elitefähigkeiten, über 20 Bosse, 12–15 Biome, über 40 Modifikatoren und über 100 legendäre Gegenstände. Abwechslung, Spielgefühl und Leistung bestimmen die endgültige Anzahl.

## Versionsübersicht und längerfristige Ziele

| Version | Ziel | Ergebnis |
| --- | --- | --- |
| 0.1.0 | Foundation · lokal spielbar | Hauptmenü, Tastatur- und Mausbedienung, Krieger, Kamera, Kollisionen und Siegelkammer |
| 0.2.0-dev | Retro-3D-Prototyp · lokal spielbar | Katakombe in Ego-Perspektive, Axt, Doppelflinte, Skelettwächter, Vorräte und Ausgangsportal |
| 0.2.0-dev.2 | Erster Endlosabstieg · lokal spielbar | Vier Raumvorlagen, sieben reguläre Gegnertypen, Regent mit drei Varianten, Segen, Flüche und manueller Ebenenspeicherpunkt |
| 0.2.0-dev.3 | Große Dungeons · lokal spielbar | Drei zusätzliche Grundrisse, Direktwahl, Karte, sechs weitere Gegner und drei neue Schusswaffen |
| 0.2.0-dev.4 | Character Evolution · lokal spielbar | Stufensystem, vier Talentpfade, lokale Charakterdatei und Kombinationsmöglichkeiten im Kampf |
| 0.2.0-dev.5 | Arsenal · lokal spielbar | 16 Baupläne, sieben Seltenheitsstufen, fünf Plätze je Schusswaffe und Waffenvergleich |
| 0.2.0-dev.6 | Into the Abyss · lokal spielbar | Drei Schlüsselsteine bis +20, acht Modifikatoren, drei Elitefähigkeiten, Bossphasen, Rekorde und Siegel |
| 0.2.0-dev.7 | Xixa Haven · lokal spielbar | Begehbare Zuflucht, Handel, Schmiede, Alchemie, Lagertruhe, Waffenkammer, Bestiarium, Trophäen und Portal |
| 0.2.0-dev.8 | Dauerfeuer · lokal spielbar | Unbegrenzte Reserven, Abschussserien, nachrückende Gruppen mit bis zu 48 Gegnern pro Ebene und dichtere Geschossfächer |
| 0.2.0-dev.9 | Weapon Rebalance · lokal spielbar | Hitze und Streuung beim Nietensturm, selbstladende Seelenlanze, Glutladungen mit Abschussbonus und Anzeigen für abgelegte Waffen |
| 0.2.0-dev.10 | Monster Mayhem · lokal spielbar | Zwölf neue Gegner mit eigenen Animationen und Fähigkeiten, Bestiarium mit 26 Arten und sechste Trophäe |
| 0.2.0-dev.11 | Blood & Chaos · lokal spielbar | Drei neue Dungeons samt Schlüsselsteinen, sechs regionale Gegner, drei Bosse mit zwei Phasenwechseln und die Trophäe Dreifache Krone |
| 0.2.0-dev.11.1 | Schussgefühl und Gegnerdruck · lokal spielbar | Direkte Trefferreaktionen, aggressiveres Nachsetzen und kürzere Pausen zwischen Salven |
| 0.2.0-dev.12 | Living Dungeons · lokal spielbar | Nachschub mit Vorwarnung, sechs optionale Ereignisse und der Rissfürst |
| 0.2.0 | Combat und erster MVP | 3D-Kampf abstimmen, aktive Fähigkeit, dauerhafter Fund, Rückkehr nach Haven und lokaler Spielstand |
| 0.3.0 | Dungeon Generation | Zusammenhängende Raumfolgen, zusätzliche Gegnergruppen, Schatztruhen und ein weiterer Boss |
| 0.4.0 | Loot & Equipment | Zufallsattribute, Seltenheiten, Inventar, Ausrüstung und Vergleich |
| 0.5.0 | Farming & Crafting | Sammelpunkte, Schmiederezepte, Herstellung, Aufwertung und Zerlegung |
| 0.6.0 | Xixa Haven | Ausbau des MVP-Rückzugsorts um Händler, Lager, Werkstätten und Ausbauoptionen |
| 0.7.0 | Character Progression | Ausbau der Talentbäume, weitere Fähigkeiten und zusätzliche Klassen nach Kampf-Abnahme |
| 0.8.0 | The Endless Descent | Tiefenrekorde, Modifikatoren, besondere Ereignisse, mechanische Bossvarianten und exklusive Funde |
| 0.9.0 | Polish & Optimization | Musik und Effekte, Balancing, Bedienbarkeit, Hardware- und Plattformtests |
| 1.0.0 | Stable Release | Vollständiger Spielumfang, stabile und dokumentierte Spielstände, Installations- und Spielanleitungen sowie freigegebene Veröffentlichung |

Controller-Unterstützung ist auf Wunsch zurückgestellt. Die erste Haven-Szene und lokale Speicherfunktionen sind im Prototyp enthalten. Weitere Handwerksrezepte, der Ausbau von Haven und zusätzliche Charakterplätze folgen iterativ. Der Termin für die Veröffentlichung hängt von technischer Abnahme, Nutzerfreigabe sowie der Prüfung von Namen, Marken, Lizenzen und Plattformanforderungen ab.
