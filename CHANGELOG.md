# Changelog

## v0.2.0-dev.12 – Living Dungeons

- Eine [Spielseite](https://cornysr.github.io/Xixa/) zeigt den Trailer, alle sechs großen Dungeons und die Downloads. GitHub Pages verwendet den Ordner `docs` des Zweigs `prototype/retro-3d`.
- [Spielpaket für Godot 4.8 und Pressematerial](docs/PRESSE.md) hinzugefügt. Das ZIP enthält die Spieldaten aus Commit `2f61f1e` als PCK, eine Startanleitung und die Schriftlizenz.

- In den sechs großen Dungeons des Endlosabstiegs treffen nach und nach weitere Gruppen ein. Die Ebene umfasst je nach Tiefe 80 bis 112 reguläre Gegner. Kurze Abschussfolgen beschleunigen den Nachschub. Nach erlittenen Treffern und jeder dritten Gruppe gibt es Atempausen.
- Der Nachschub kündigt sich mit Warnton, Kartenzeichen und animierten Runen an. Vor der Ankunft prüft das Spiel die Positionen und den Abstand zum Spieler erneut.
- Ein optionaler Altar bietet pro Ebene eines von sechs Ereignissen. Die Auswahl hängt vom Startwert des Durchlaufs, der Ebene und dem Gebiet ab. Erfolgreiche Ereignisse bringen Taler, Dauerfeuer und gegebenenfalls einen Bauplan.
- Der Schatzgoblin, drei zerstörbare Dämonenportale und der Rissfürst haben eigene Pixelanimationen. Die Hilfe zeigt die neue Eingabe E am Altar.
- Die Schlüsselsteinrouten, die kleinen Einstiegsräume und die Waffenwerte bleiben unverändert. Speicherpunkte verwenden Format 5. Die bisherigen Formate bleiben lesbar.
- Neue Tests prüfen Ereignisse, Pause, Belohnungen, Altar und Portal. Die Laufzeittests unterstützen nun `--living`.

## v0.2.0-dev.11.1 – Schussgefühl und Gegnerdruck (lokal)

- Alle vier Schusswaffen haben eigene Schussklänge und Rückstoßbewegungen. Die Flinte wirft beim Nachladen die leeren Hülsen aus. Beim Nietensturm fliegen sie während der Salve. Die Seelenlanze sendet einen türkisfarbenen Impuls aus. Der Glutwerfer lässt die Sicht auf das Ziel frei.
- Die Waffe merkt sich einen knapp zu frühen Klick für fünf Physikschritte. Schaden, Feuerrate, Nachladezeiten, Streuung und Zielrichtung bleiben gleich.
- Treffer lassen Gegner kurz aufzucken. Schildtreffer erzeugen Funken, tödliche Waffentreffer ein eigenes Signal am Fadenkreuz. Gleichartige Trefferklänge einer Explosion werden gebündelt.
- Nach dem ersten Schuss sprinten schwere Gegner heran, schnelle Gegner laufen über die Flanken und vier Fernkämpfer wechseln zwischen Salven die Position. In großen Dungeons rücken die Gruppen schneller nach.
- Bei halbem Leben verliert die Schildwacht dauerhaft ihren Schild und verfolgt dich schneller. Bestiarium und Gegenmaßnahmen wurden aktualisiert.
- Neue Kampftests und ein reproduzierbarer Vergleich für sechs Gebiete mit je drei Startwerten.

## v0.2.0-dev.11 – Blood & Chaos (lokal)

- Blutkathedrale, Seuchensumpf und Knochenfestung mit je über 200 begehbaren Feldern, eigenen Wänden, Böden, Lichtstimmungen und 48 Gegnern. Die Karte passt sich der Größe an.
- Glockenrufer, Sichelflügel, Giftkröte, Sumpfmücke, Beinballiste und Sturmbock kämpfen in ihren Heimatgebieten und in der Eskorte des jeweiligen Bosses.
- Blutseraph, Sumpfmutter und Knochenmarschall wechseln bei zwei Dritteln und einem Drittel Leben die Angriffsmuster. Der Direktstart führt auf Ebene 3 zum passenden Boss.
- Sechs Schlüsselsteinrouten bis +20 mit getrennten Bestzeiten. Je Siegeleffekt gilt der höchste Rang. Die Waffenwerte bleiben unverändert.
- 35 Einträge im Bestiarium und die siebte Trophäe Dreifache Krone. Meisterjäger bleibt ab 26 Arten erhalten.
- Charakterformat 5 und Speicherpunktformat 4 laden ältere Daten. Beim nächsten Speichern wechselt die jeweilige Datei in das neue Format. Ältere Spielversionen können die neue Datei nicht laden.
- Das neue Testprogramm `tests/blood.gd` prüft unter anderem die Angriffsmuster, den Gebietswechsel, die Trophäe und die Übernahme älterer Spielstände.

## v0.2.0-dev.10 – Monster Mayhem (lokal)

- Zwölf Gegnerarten mit eigenen Pixelanimationen und Fähigkeiten eingebunden. Schattenläufer und Blutegel erscheinen bereits in der Siegelgruft. Die großen Dungeons erhalten unterschiedliche Gruppen.
- Das Bestiarium enthält 26 Arten. Sohlenschreiber bleibt für 14 Arten erhalten. Meisterjäger belohnt das vollständige Bestiarium.
- Wiederbelebte Gegner und die Brut des Fleischkolosses zählen im Kampf für das Portal. Beute, XP und der gespeicherte Abschussstand beziehen sich weiterhin auf die ursprüngliche Gruppe.
- Der Bombardier zeigt die Zeit bis zum Einschlag unter dem Fadenkreuz. Der Kettenwächter visiert sein Ziel mit einer orangefarbenen Linie an und zieht es mit einer sichtbaren Kette heran.
- Vor der Knochenwand kündigen aufsteigende Knochen den Standort an. Steht dort beim Auslösen eine Figur, feuert der Beschwörer stattdessen eine Salve. Beim Verschwinden der Wand bleiben keine Blutflecken in der Luft zurück.
- Türkise Ringe markieren Beschwörungen während ihrer ersten 0,7 Sekunden. Alle sechs Trophäen stehen mittig auf dem Podest in Haven.
- Das neue Testprogramm `tests/monsters.gd` prüft die Gegnerfähigkeiten und ihre Gegenmaßnahmen. Die Bildzeitmessung unterstützt nun alle drei großen Dungeons.

## v0.2.0-dev.9 – Weapon Rebalance (lokal)

- Die Doppelflinte behält ihre zwei Schüsse, ihr Nachladetempo und die unbegrenzte Reserve. Der Nietensturm schießt bei über 50 % Hitze langsamer und streut stärker. Er bleibt jederzeit feuerfähig, solange sein Magazin geladen ist.
- Die Seelenlanze nutzt 100 Energie und verbraucht 25 pro Schuss. Der Glutwerfer hat drei Ladungen und gewinnt alle fünf Sekunden eine zurück. Jeder direkte Abschuss mit einer anderen Waffe spart eine Sekunde.
- Hitze sinkt und Ladungen wachsen auch nach dem Wechsel. Dauerfeuer füllt beide konventionellen Magazine und beschleunigt die Regeneration um 25 %. Es setzt die Hitze und die Ladungen nicht zurück.
- Fadenkreuz, Waffenanzeige und Arsenal zeigen die neuen Regeln. Kleine Balken neben der aktiven Waffe zeigen die Abkühlung und den Ladefortschritt der anderen Waffen.
- Die bisherigen Profil- und Speicherformate bleiben gültig.

## v0.2.0-dev.8 – Dauerfeuer (lokal)

- Die Siegelgruft beginnt mit 16 Gegnern, der Frostgang mit 18 und die drei großen Dungeons mit jeweils 48. Nach dem ersten Schuss oder Abschuss rücken weitere Gegner durch die Gänge vor. Die letzten Überlebenden suchen den Spieler.
- Alle vier Schusswaffen feuern schneller und laden aus unbegrenzten Reserven nach. Der automatische Waffenwechsel entfällt. Nietensturm, Seelenlanze und Glutwerfer haben größere Magazine. Flinte und Nietensturm zeigen mehr Leuchtspuren.
- Vier Abschüsse in Folge mit jeweils maximal 2,5 Sekunden Abstand geben vier Sekunden Dauerfeuer ohne Nachladen. Munitionspäckchen geben acht Sekunden, der Segen Pulverkammer 15 Sekunden beim nächsten Ebenenstart.
- Kantor, Orakel, Netzspinne, Irrlicht, Prismenwächter, Nachtflügel und Regenten feuern dichtere Salven. Normale und reflektierte Kugeln verursachen acht statt zwölf Grundschaden. Bis zu 96 gegnerische Geschosse nutzen wiederverwendbare Sprites.
- Beim Fortsetzen nach einer Pause direkt nach einem Abschuss bleiben die Bewegungen der Fragmente erhalten.
- Manuelle Ebenenstarts nutzen Format 3 und lesen Format 1 und 2. Das Charakterprofil bleibt bei Format 4.

## v0.2.0-dev.7 – Xixa Haven (lokal)

- Eine begehbare Zuflucht mit Buntglasfenstern, Fackeln, sieben Stationen und einem Abstiegsportal ergänzt. H führt nach Haven, E benutzt eine Station und Tab öffnet den Wegweiser.
- Taler, Eisen und Kräuter als Beute eingeführt. Der Händler tauscht Rohstoffe. In der Schmiede lassen sich alle zwölf regulären Waffenmods herstellen und bis Episch verbessern.
- Blutklee, Steinhaut und Feueratem im Labor, eine Lagertruhe und einen Trankplatz für Q hinzugefügt. Der erste Trank bei leerem Gürtel wird direkt angelegt.
- Die Waffenkammer öffnet das Arsenal. Das Bestiarium zählt Abschüsse je Feindart. Fünf Trophäen halten Fortschritte fest, darunter die bronzene Wegmarke aus der Siegelgruft.
- Das Portal verbindet Haven mit dem normalen Abstieg, den drei großen Dungeons, Schlüsselsteinen und dem manuellen Speicherpunkt. Die Rückkehr nach Haven beendet den Lauf.
- Das Charakterprofil speichert die neuen Werte in Format 4. Die Formate 1 bis 3 und die bisherige Wahl für Autospeichern bleiben lesbar. Bestehende Ebenenspeicherpunkte behalten ihr eigenes Format.

## v0.2.0-dev.6 – Into the Abyss (lokal)

- Im Hauptmenü öffnet K die Schlüsselauswahl mit Vorschau auf Dungeon, Bossmechanik, Modifikatoren, Belohnung und persönliche Bestzeit.
- Drei unabhängige Schlüsselsteine von +1 bis +20 eingebaut. Ein Lauf umfasst einen großen Dungeon, eine Segenswahl und den Kampf in der Bossarena. Die optionale Uhr ermöglicht bis zu drei Stufen Fortschritt.
- Kronenwächter, Sturmrufer und Blutfresser mit Pixelkronen, Kartenmarkern und Trefferanzeige ergänzt. Die drei Regenten lösen auf zwei Lebensschwellen Dornenfallen, Glutwellen oder Spiegelstürme aus.
- Acht Modifikatoren, Truhen mit Bauplänen, Abschluss-XP und drei Siegel mit je fünf Rängen eingeführt. Der normale Abstieg behält seine Regeln und seinen Speicherplatz.
- Charakterprofil um Rekorde pro Dungeon und Stufe erweitert. Das neue Format 3 liest auch die Formate 1 und 2. Die bisherige Wahl für Autospeichern bleibt erhalten.
- Knochenfragmente teilen sich Geometrie und Kollisionsformen. Schädel und Knochen am Eingang verwenden dieselben Materialien wie die späteren Treffer.
- Alle drei Schlüsselsteinläufe auf +1 mit simulierten Eingaben geprüft. Weitere Tests decken unter anderem Bossphasen, Eliten, Speicherformate und Aufstiege bis +20 ab.

## v0.2.0-dev.5 – Arsenal (lokal)

- Arsenal mit fünf Plätzen je Schusswaffe, direktem Vergleich, eigener Tastatursteuerung und Pausenfunktion über I hinzugefügt.
- Zwölf kombinierbare Mods für alle vier Schusswaffen und vier individuelle legendäre Waffenvarianten eingebaut. Die Kriegsaxt bleibt unverändert.
- Gegner liefern zufällige Baupläne in sieben Seltenheitsstufen. Regenten geben bevorzugt besondere Effekte. Höhere Ränge ersetzen schwächere Funde automatisch.
- Den Nietensturm mit Blitzsprüngen, die Seelenlanze mit wachsendem Schaden und den Glutwerfer mit einer zweiten Detonation ausgestattet. „Der letzte Atemzug“ verschießt 14 Schrotkugeln und verteilt bei Abschüssen Splitter.
- Charakterdatei auf Version 2 erweitert. Dateien aus Version 1 bleiben lesbar. Das Arsenal teilt die bisherige Einstellung für Autospeichern.
- Arsenal mit 1.000 Seeds, allen Rängen, realen Waffenangriffen, simulierten Eingaben und einem frischen Import geprüft.

## v0.2.0-dev.4 – Character Evolution (lokal)

- XP für Gegner, Regenten und Portale, Stufen 1 bis 17 und einen Talentpunkt pro Aufstieg eingeführt.
- 24 Talente in vier kombinierbaren Pfaden umgesetzt. Dazu gehören die Schlüsseltalente Blutrausch, Glaskanone, Fleischwolf und Seelenernte.
- Talentbaum mit eigenen Pixelsymbolen, Erläuterungen, Freischaltbedingungen und kostenlosem Neuverteilen im Hauptmenü ergänzt. T pausiert den Kampf während der Auswahl.
- Eigene Charakterdatei mit optionalem Autospeichern hinzugefügt. Das Format der manuellen Ebenenstände bleibt erhalten.
- Frost, Flüche, kritische Treffer, Blitzsprünge, Kettenexplosionen und zeitweilige Geisterbegleiter im Kampf umgesetzt. Die Anzeige zeigt Stufe, XP-Fortschritt und freie Talentpunkte.

## v0.2.0-dev.3 – Große Dungeons und Schusswaffen (lokal)

- Nietensturm, Seelenlanze und Glutwerfer mit eigenen Pixelgrafiken, Geräuschen, Magazinen und Schadensarten ergänzt. Die Axt bleibt die einzige Nahkampfwaffe.
- Drei große Dungeons mit getrennten Wegen, Lichtstimmungen, Wandmotiven und einer Übersichtskarte eingebaut. Ein Einstieg auf Ebene 1 ist über „Große Dungeons“ möglich.
- Netzspinne, Pulverbalg, Scharfschütze, Schlund, Irrlicht und Prismenwächter mit sechs unterschiedlichen Angriffsweisen hinzugefügt.
- Der Segen Eisenhagel erhöht den Grundschaden aller Schusswaffen. Pulverkammer ergänzt alle vier Munitionsarten.
- Speicherformat 2 übernimmt die gewählte Route und jede Munitionsreserve. Stände aus Version 1 bleiben lesbar.
- Wegsuche auf mehrere Physikschritte verteilt, Routen wiederverwendet und den statischen Teil der Karte zwischengespeichert. Tests für die neuen Kämpfe und vollständige Durchläufe hinzugefügt.

## v0.2.0-dev.2 – Endlosabstieg (lokal)

- Das Portal führt über die Auswahl eines Segens zur nächsten Ebene. Vier Raumvorlagen, vier Flüche und zehn Segen bilden die ersten Bausteine für längere Abstiege.
- Höllenhund, Kantor, Orakel, Brecher, Schildwacht, Nachtflügel und Regent mit eigenen Pixelanimationen ergänzt. Alle drei Ebenen erwartet den Spieler eine von drei Varianten des Regenten.
- Warnkreise, Feuerkugeln, Bossleiste, Übersicht der Segen und automatischen Wechsel zur Axt ergänzt. Nachladen und Waffenwechsel können während einer laufenden Aktion vorgemerkt werden.
- Manuellen Speicherpunkt am Ebenenstart mit Prüfung vor dem Laden und Bestätigung vor dem Ersetzen eingebaut.
- Gleichzeitig sichtbare Geschosse, Blutspuren und Fragmente begrenzt. Raum- und Partikelmaterialien werden wiederverwendet.
- Eingabetest bis hinter den ersten Boss, Einzeltests der späteren Mechaniken und wiederholbare Bildzeitmessung ergänzt.

## v0.2.0-dev – Retro-3D-Prototyp (lokal)

- Den Einstieg auf dem Zweig `prototype/retro-3d` mit einer begehbaren 3D-Katakombe verbunden. Die 2D-Foundation bleibt als eigener Teststand verfügbar.
- Freie Sicht per Maus, Sprint, Sprung, Axt, Doppelflinte, Nachladen und Versorgung ergänzt.
- Acht animierte Skelettwächter mit Wegsuche, unterbrechbaren Hieben und Trefferreaktionen platziert.
- Fackeln, Schatten, Nebel, Blutspritzer, Knochenfragmente und synthetische Klänge ergänzt.
- Nach dem letzten Wächter öffnet sich das Ausgangsportal. Pause, Niederlage, Abschluss, Neustart und Menürückkehr sind spielbar.
- Automatische Tests für den vollständigen Abstieg mit jeder Waffe ergänzt.

## v0.1.0 – Foundation (lokal)

- Godot-4.8-Projekt mit GDScript, Compatibility-Renderer und Linux-Starter angelegt.
- Hauptmenü mit Tastaturfokus, Mausbedienung und Steuerungshilfe ergänzt.
- Ersten begehbaren Raum mit vier Feuerschalen, zwei Sarkophagen und drei aktivierbaren Siegeln gebaut.
- Krieger mit Laufanimation, diagonaler Bewegung, Kollisionen und begrenzter Folgekamera umgesetzt.
- Automatisierten Rundgang mit Eingabe-, Bewegungs-, Kamera- und Kollisionsprüfungen ergänzt.
- Controller-Unterstützung auf einen späteren Meilenstein verschoben.

## Konzept

- Konzeption für v0.1.0 Foundation und den ersten vollständigen Spielkreislauf ausgearbeitet.
- Welt, Spielfiguren, Kampf, Loot, Dungeon-Regeln und Benutzeroberfläche entworfen.
- Godot-Struktur, Speichergrenzen, Abnahmekriterien, Performance-Messung und technische Risiken dokumentiert.
