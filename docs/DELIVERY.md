# Umsetzung, Abnahme und Risiken

## Reihenfolge

Für die nächsten Spielupdates gilt die [Roadmap](../ROADMAP.md). Die folgenden Punkte beschreiben den ursprünglichen Weg von der Foundation zum MVP.

1. **Foundation starten.** Godot-Version festlegen, Compatibility-Projekt und Eingabeaktionen anlegen. Hauptmenü mit sichtbarem Fokus und Wechsel in den Testraum bauen.
2. **Bewegung absichern.** Spieler, Kamera und Testraum mit Außenwänden und Innenhindernissen zusammenführen. Tastatur und Maus prüfen. Foundation nach bestandener Abnahme als v0.1.0 erfassen.
3. **Kampf isolieren.** Im 3D-Prototyp Axt, Flinte, Wächterzustände, Nachladen und Trefferanzeige abstimmen. Ausweichen und Unterbrechen im Nahkampf prüfen.
4. **Expedition schließen.** Haven, Katakomben, Beute, Siegel und Rückkehr verbinden. Funde beim sicheren Abschluss verbuchen. Seit Character Evolution erhält der Charakter die XP bereits im Dungeon.
5. **Persistenz vervollständigen.** JSON v1, Validierung, Speicheraustausch, Fehlermeldungen, Neustart und Fortsetzen umsetzen. Anschließend den MVP auf Desktop und verfügbarer Handheld-Hardware abnehmen.
6. **Dungeon variieren.** Aus den drei bestehenden Räumen Vorlagen ableiten. Graph, Platzierung und Erreichbarkeitsprüfung vor weiteren Varianten und einem Boss abnehmen.

Jeder Schritt erhält einen überprüfbaren Git-Änderungssatz und einen Changelog-Eintrag, sobald sich das Produktverhalten ändert. Relevante Entscheidungen werden bei den zuständigen Dokumenten festgehalten. Testprotokolle nennen Revision, Godot-Version, Plattform, Eingabegerät und Ergebnis.

## Teststand v0.2.0-dev.12

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Nach einem frischen Import aus dem Git-Index bestanden alle 2.634 Einzelprüfungen aus 14 Testprogrammen. Die Spiel- und Testdaten lagen in isolierten Verzeichnissen.

- [living.gd](../tests/living.gd) prüfte in 107 Schritten unter anderem die sechs Ereignisse, ihre Auswahl in allen Regionen, Start mit E, Pausen, Ankunftsgrenzen, freie Plätze, Kampfgeschwindigkeit, Flucht, Belohnungen und den Portalzustand. Die Truhe wurde über die vollen 45 Sekunden simulierter Spielzeit geprüft. Für die isolierten Ereignisprüfungen bleiben reguläre Gegner stehen. Die Tests beseitigen Ereignisgegner gezielt.
- [traverse.gd](../tests/traverse.gd) durchlief die sechs großen Dungeons mit simulierten Maus- und Tastatureingaben und Startwert 20. Die Figur erreichte jeweils nach 80 regulären Gegnern und etwaigen Beschwörungen das Portal. Die optionalen Altäre blieben dabei ungenutzt. [abyss.gd](../tests/abyss.gd) schloss alle sechs Schlüsselsteinrouten auf +1 mit je 48 regulären Dungeon-Gegnern und anschließender Arena ab.
- Die Speicherprüfungen deckten die Formate 1 bis 5, die bisherige Grenze von 48 in Format 4 und einen gespeicherten Durchlauf mit 80 regulären Abschüssen ab. Für die Prüfung tiefer Ebenen mit bis zu 112 Gegnern wurden die Wellen zeitlich beschleunigt.
- Sichtprüfung unter X11 für Altäre, Hinweise, Warnzeichen, Portale, Schatzgoblin und Rissfürst. Die Gameplay-Vorschau zeigt vorbereitete Begegnungen mit angehaltener regulärer Gegnersimulation. Die Audioausgabe der Aufnahme wurde auf Übersteuerung geprüft. Ein Hörtest sowie längere Spieltests mit unterschiedlichen Startwerten und Charakterstufen stehen aus.

### Bildabstände unter Last

[profile.gd](../tests/profile.gd) lief unter X11 mit Compatibility-Renderer, Radeon RX 6600 XT, Mesa 26.2.4, Dummy-Audio, 1280 × 720 und einem Limit von 60 FPS. Nach 45 Aufwärmbildern folgten jeweils 240 Messbilder. Alle Läufe verwendeten `--large --talents --mods --barrage` mit bis zu 96 gleichzeitigen feindlichen Geschossen. Die Variante `--living` simuliert sechs Abschüsse zu Beginn und lässt die natürliche Aktivierung laufen. Alle drei Messungen enthielten einen Altar und tatsächlich eingetroffenen Nachschub. Der zusätzliche Schlüsselsteintest aktivierte alle 48 Gegner gleichzeitig und beschwor sechs weitere im ersten Messbild.

| Gebiet und Zusatzoptionen | Median | 95. Perzentil | Maximum | Bilder über 20 ms |
| --- | ---: | ---: | ---: | ---: |
| Blutkathedrale `--living --cathedral` | 16,67 ms | 16,83 ms | 19,18 ms | 0 |
| Seuchensumpf `--living --marsh` | 16,66 ms | 16,83 ms | 18,97 ms | 0 |
| Knochenfestung `--living --fortress` | 16,66 ms | 16,89 ms | 19,87 ms | 0 |
| Knochenfestung +12 `--key --fortress --summons` | 16,67 ms | 16,88 ms | 33,36 ms | 4 |

Das Ziel von höchstens 16,7 ms am 95. Perzentil bleibt offen. Die drei kurzen Nachschubtests decken keine langen Überlebenskämpfe oder andere Hardware ab.

## Teststand v0.2.0-dev.11.1

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Alle 2.521 Einzelprüfungen in 13 Programmen bestanden im Arbeitsverzeichnis und nach frischem Import der für Git ausgewählten Projektdateien mit isolierten Datenverzeichnissen.

- [combat.gd](../tests/combat.gd) prüft in 60 Schritten unter anderem die Annäherung, das Ausweichen während der Schlagwarnung, die Schussrichtung beim Seitenschritt, den Schildbruch, die Eingabepufferung, die Hülsen in der Pause und die Flugbahn des Glutwerfers. [barrage.gd](../tests/barrage.gd) prüft weiterhin die ursprünglichen Schusszahlen bei gehaltener Maustaste.
- [traverse.gd](../tests/traverse.gd) erreichte mit simulierten Tastatur- und Mauseingaben alle sechs Portale nach jeweils 48 regulären Gegnern und etwaigen Beschwörungen. [abyss.gd](../tests/abyss.gd) schloss alle sechs Schlüsselsteinrouten auf +1 samt Arena ab.
- Die Sichtprüfung unter X11 umfasste alle vier Schusswaffen, die Nachladebewegung und den Wechsel der Schildwacht zum ungeschützten Angriff. Die Tonspur der Aufnahme enthielt keine übersteuerten Abtastwerte. Ein Hörtest an Lautsprechern oder Kopfhörern steht aus.

### Vergleich des Gegnerdrucks

[pressure.gd](../tests/pressure.gd) lief mit 60 Physikschritten je Sekunde gegen `ca0911f` und die neue Version. Für jedes der sechs großen Gebiete gab es drei Starts mit den Werten 20, 43 und 76. Die Figur schießt einmal in die Wand hinter sich und bleibt bis zum Tod oder höchstens acht Sekunden stehen.

| Mittel über 18 Starts | dev.11 | dev.11.1 |
| --- | ---: | ---: |
| Verlorene Lebenspunkte von 100 | 60,22 | 70,61 |
| Zeit bis zum ersten Treffer | 2,445 s | 2,390 s |

Bei einem einzelnen Skelettwächter aus acht Metern sank die Zeit bis zum ersten Hieb nach Schussalarm von 251 auf 186 Physikschritte. Ohne Schuss blieb sie bei 251. Die Schlagwarnung dauert weiter 0,58 Sekunden, der Hieb kostet 16 Lebenspunkte. Die Messung im Stand zeigt die Folgen ausbleibender Gegenwehr. Sie lässt keine Aussage über die Sterberate beim aktiven Spielen zu.

### Bildabstände unter Last

[profile.gd](../tests/profile.gd) lief unter X11 mit Compatibility-Renderer, Radeon RX 6600 XT, Mesa 26.2.4, Dummy-Audio, 1280 × 720 und einem Limit von 60 FPS. Nach 45 Aufwärmbildern folgten jeweils 240 Messbilder. Die Optionen `-- --large --talents --mods --key --barrage` aktivierten 48 Gegner auf +12, vier Modifikatoren, Dauerfeuer und sechs zusätzliche Geschossringe mit bis zu 96 gleichzeitigen Geschossen.

| Gebiet und Zusatzoptionen | Median | 95. Perzentil | Maximum | Bilder über 20 ms |
| --- | ---: | ---: | ---: | ---: |
| Blutkathedrale `--cathedral` | 16,66 ms | 17,00 ms | 33,41 ms | 5 |
| Seuchensumpf `--marsh` | 16,66 ms | 17,00 ms | 36,22 ms | 2 |
| Knochenfestung `--fortress` | 16,66 ms | 16,88 ms | 25,32 ms | 2 |
| Knochenfestung `--fortress --summons` mit sechs Beschwörungen | 16,67 ms | 16,93 ms | 21,38 ms | 1 |

Das Ziel von höchstens 16,7 ms am 95. Perzentil bleibt offen. Zehn von 960 Bildern dauerten länger als 20 ms.

## Teststand v0.2.0-dev.11

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Im Arbeitsverzeichnis und nach frischem Import der für Git ausgewählten Projektdateien bestanden jeweils 2.461 Prüfungen aus zwölf Testprogrammen mit isolierten Datenverzeichnissen.

- [blood.gd](../tests/blood.gd) prüft in 135 Einzelprüfungen unter anderem die sechs neuen Gegner, die Bossphasen, die Dreifache Krone, den Einstieg in Haven und die Übernahme älterer Profile und Speicherpunkte.
- [expeditions.gd](../tests/expeditions.gd) erreichte jedes freie Feld. Die Blutkathedrale enthält 212, der Seuchensumpf 211 und die Knochenfestung 207 freie Felder. Die drei ursprünglichen Gebiete haben 132 bis 150.
- [traverse.gd](../tests/traverse.gd) erreichte mit simulierten Maus- und Tastatureingaben in allen sechs Dungeons das Portal nach je 48 ursprünglichen Gegnern und etwaigen Beschwörungen. [abyss.gd](../tests/abyss.gd) schloss zusätzlich alle sechs Routen auf +1 samt Arena ab. Beide Prüfungen nutzten Seed 20. Die Freischaltung bis +20 wurde für jede Route separat mit dem Fortschrittssystem geprüft.
- Sichtprüfung unter X11 für Direktwahl, Schlüsselmenü, die drei Eingänge, Angriffsankündigungen, Bosskämpfe und das Podest mit sieben Trophäen.

[profile.gd](../tests/profile.gd) lief unter X11 mit Compatibility-Renderer, Radeon RX 6600 XT, Mesa 26.2.4, Dummy-Audio, 1280 × 720 und einem Limit von 60 FPS. Nach 45 Aufwärmbildern folgten jeweils 240 Messbilder. Die Optionen `-- --large --talents --mods --key --barrage` aktivierten 48 Gegner auf +12, vier Modifikatoren, Dauerfeuer und sechs zusätzliche Geschossringe. In jeder Messung waren bis zu 96 feindliche Geschosse gleichzeitig aktiv.

| Gebiet und Zusatzoptionen | Median | 95. Perzentil | Maximum | Bilder über 20 ms |
| --- | ---: | ---: | ---: | ---: |
| Blutkathedrale `--cathedral` | 16,67 ms | 16,90 ms | 33,27 ms | 3 |
| Seuchensumpf `--marsh` | 16,66 ms | 16,88 ms | 25,70 ms | 1 |
| Knochenfestung `--fortress` | 16,67 ms | 16,88 ms | 36,07 ms | 1 |
| Knochenfestung mit sechs zusätzlichen Gegnern `--fortress --summons` | 16,67 ms | 16,92 ms | 22,45 ms | 1 |

Das Ziel von 16,7 ms beim 95. Perzentil bleibt offen. Einzelne längere Bilder, unterschiedliche Seeds, die Zeitziele der neuen Routen und die Leistung auf weiterer Hardware brauchen längere Spieltests.

## Teststand v0.2.0-dev.10

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Im Arbeitsverzeichnis und nach frischem Import bestanden je 1.912 Prüfungen aus elf Testprogrammen mit isolierten Datenverzeichnissen.

- [monsters.gd](../tests/monsters.gd) ergänzt 155 Prüfungen. Die Verteilung der Gegner wurde mit 40 Seeds geprüft. Vorbereitete Kämpfe decken alle zwölf Fähigkeiten, Ausweichen, Unterbrechen, Schadensverteilung, Zeitfenster, Wandkollision und Abbruch der Gefahren beim Öffnen des Portals ab. Tötungen von Beschwörungen ergänzten die Abschussserie, ohne erneut Beute oder XP auszulösen. Mit einem lebenden Blutegel blieb die Segenswahl selbst direkt am Portal gesperrt.
- [traverse.gd](../tests/traverse.gd) schloss mit simulierten Maus- und Tastatureingaben alle drei großen Dungeons mit Seed 20 ab. Nach den jeweils 48 ursprünglichen Feinden und allen Beschwörungen blieben 86 LP in den Moosgärten, 100 in der Eisengießerei und 92 im Sternenarchiv. [abyss.gd](../tests/abyss.gd) meisterte die drei Schlüsselsteine auf +1 einschließlich Bossarena. [depths.gd](../tests/depths.gd) erreichte nach Speichern und Laden Ebene 4.
- Die Sichtprüfung bei 1280 × 720 umfasste vorbereitete Begegnungen mit den zwölf Arten, den Countdown des Bombardiers beim Geradeausschauen, die Kette während des Heranziehens, die Warnung vor der Knochenwand, Beschwörungen, die letzte Seite des Bestiariums und das Podest mit sechs Trophäen.

[profile.gd](../tests/profile.gd) lief unter X11 mit Compatibility-Renderer, Radeon RX 6600 XT, Mesa 26.2.4, Dummy-Audio, 1280 × 720 und einem Limit von 60 FPS. Pro Lauf wurden nach 45 Aufwärmbildern 240 Bildabstände gemessen. Alle Läufe verwendeten Seed 20, 48 aktivierte Gegner und `-- --large --talents --mods --key` auf +12. Die Belastungsläufe mit `--barrage` enthielten sechs zusätzliche Geschossringe und Dauerfeuer. Mit `--summons` wurden im ersten Messbild zusätzlich sechs Gegner beschworen.

| Szene | Max. Geschosse | Median | p95 | Maximum |
| --- | ---: | ---: | ---: | ---: |
| Moosgärten ohne Zusatzringe | 28 | 16,67 ms | 16,83 ms | 23,16 ms |
| Moosgärten mit Zusatzringen | 96 | 16,66 ms | 16,98 ms | 38,46 ms |
| Eisengießerei mit Zusatzringen | 96 | 16,67 ms | 16,86 ms | 19,08 ms |
| Sternenarchiv mit Zusatzringen | 96 | 16,66 ms | 16,89 ms | 30,23 ms |
| Moosgärten mit Zusatzringen und Beschwörungen, Lauf 1 | 96 | 16,66 ms | 16,93 ms | 30,11 ms |
| Moosgärten mit Zusatzringen und Beschwörungen, Lauf 2 | 96 | 16,66 ms | 16,87 ms | 36,82 ms |

Die kurzen Messungen auf einem Rechner ergeben keine Garantie für durchgehend 60 FPS. Das p95-Ziel von 16,7 ms bleibt offen. Ein früherer Lauf in der Eisengießerei erreichte 39,49 ms, zwei Kontrollläufe mit zusätzlicher Protokollierung 20,54 und 19,78 ms. Die Ursache der einzelnen langen Bildabstände ist ungeklärt. Längere Läufe, hörbare Audioausgabe und schwächere Hardware bleiben zu prüfen.

## Teststand v0.2.0-dev.9

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Im Arbeitsverzeichnis und nach frischem Import bestanden je 1.745 Prüfungen aus zehn Testprogrammen mit isolierten Datenverzeichnissen.

- [barrage.gd](../tests/barrage.gd) umfasst 107 Prüfungen. Bei 16 Sekunden gehaltener Feuertaste gegen eine Wand ohne Abschüsse und Kisten blieb die Flinte bei 23 Schüssen. Gegenüber dev.8 sank die Schusszahl beim Nietensturm von 152 auf 92, bei der Seelenlanze von 22 auf 11 und beim Glutwerfer von 20 auf 6. Die Messung erfasst weder Flächenschaden noch Treffergenauigkeit im Gefecht.
- Geprüft wurden unter anderem die Hitzeschwelle, Abkühlung nach einem Wechsel, Fortsetzen bei gehaltener Feuertaste, Pausieren, Ladezeiten, Abschussboni sowie Wechsel und Kombinationen von Mods und Talent. [expeditions.gd](../tests/expeditions.gd) prüfte eine Explosion nach dem Wechsel zur Seelenlanze. Der vierte Abschuss löste Dauerfeuer aus, ohne den Werfer aufzufüllen.
- Der Testspieler in [traverse.gd](../tests/traverse.gd) wechselt bei Hitze oder leerem Speicher über die Zifferntasten. Mit Seed 20 erreichte er in allen drei großen Dungeons nach je 48 Abschüssen das Portal. In den Moosgärten blieben 84 LP, in der Eisengießerei und im Sternenarchiv je 100 LP. [abyss.gd](../tests/abyss.gd) schloss alle drei Schlüsselsteine auf +1 einschließlich der Arenen mit je 60 Abschüssen ab.
- Bei 1280 × 720 wurden die Steuerungshilfe, das Fadenkreuz bei hoher Hitze, die Energieanzeige, der Countdown, die Balken für abgelegte Waffen sowie die Waffenvorschau geprüft. Die Grafik des Glutwerfers wurde angehoben, damit der Hinweis darunter frei steht.
- [profile.gd](../tests/profile.gd) lief unter X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4, Dummy-Audio, 1280 × 720 und 60-FPS-Limit mit 45 Aufwärmbildern und je 240 Messbildern. In den Moosgärten auf +12 mit 48 aktivierten Gegnern und `-- --large --talents --mods --key` wurden bis zu 31 gegnerische Geschosse erfasst. Median 16,67 ms, p95 17,09 ms, Maximum 26,57 ms. Zwei Belastungsläufe mit zusätzlichem `--barrage` erreichten jeweils 96 Geschosse. Median 16,65 und 16,67 ms, p95 16,97 und 16,88 ms, Maximum 23,18 und 26,46 ms.

Das p95-Ziel von 16,7 ms bleibt offen. Die Eingabetests mit Waffenwechsel zeigen, dass diese Routen spielbar sind. Ob sich das Wechseltempo bei längeren Läufen, höheren Schlüsselstufen und anderen Talentkombinationen gut anfühlt, bleibt im Spieltest zu bewerten.

## Teststand v0.2.0-dev.8

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Im Arbeitsverzeichnis und nach frischem Import bestanden je 1.715 Prüfungen aus zehn Testprogrammen mit isolierten Datenverzeichnissen.

- [barrage.gd](../tests/barrage.gd) umfasst 78 Prüfungen. Bei 16 Sekunden gehaltener Feuertaste gegen eine Wand ohne Kisten oder Abschüsse feuerte die Doppelflinte 23-mal, der Nietensturm 152-mal, die Seelenlanze 22-mal und der Glutwerfer 20-mal. Im anschließenden Dauerfeuer durchlief jede Waffe mindestens ein volles Magazin ohne Nachladepause.
- Weitere Prüfungen decken Serien, Waffenwechsel, Dauerfeuer in der Pause, Fortsetzen direkt nach mehreren Abschüssen, Wiederverwendung von Geschossen, Nachrücken und getrennte, erreichbare Startpunkte auf allen sieben Grundrissen ab. Die Speicherprüfungen umfassen Ebenenstarts der Formate 1 bis 3 sowie fehlerhafte Altdaten.
- Mit simulierten Maus- und Tastatureingaben erreichten Axt und Doppelflinte jeweils das erste Portal nach 16 Abschüssen. [depths.gd](../tests/depths.gd) erreichte nach Speichern und Laden Ebene 4. [traverse.gd](../tests/traverse.gd) schloss die drei großen Dungeons mit Seed 20 und je 48 Abschüssen ab. [abyss.gd](../tests/abyss.gd) schloss auf +1 alle drei Schlüsselsteine einschließlich Arena mit je 60 Abschüssen ab.
- Die Sichtprüfung bei 1280 × 720 umfasste Steuerungshilfe, Magazinanzeige, Serie, Dauerfeuer, Minikarte und Bosskampf. Eine Überlappung in der Hilfe wurde korrigiert und die neue Ansicht geprüft.
- [profile.gd](../tests/profile.gd) lief unter X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4, Dummy-Audio, 1280 × 720 und 60-FPS-Limit mit 45 Aufwärmbildern und jeweils 240 Messbildern. Die Moosgärten auf +12 enthielten 48 aktivierte Gegner. Mit `-- --large --talents --mods --key` wurden bis zu 31 gegnerische Geschosse gleichzeitig erfasst. Der Median betrug 16,66 ms, p95 16,89 ms und das Maximum 19,86 ms. Zwei Belastungsläufe mit zusätzlichem `--barrage` erzeugten je sechs künstliche Geschossringe und erreichten das Limit von 96 gleichzeitigen Projektilen. Median 16,66 und 16,67 ms, p95 16,91 und 16,88 ms, Maximum 21,17 und 22,79 ms.

Das p95-Ziel von 16,7 ms bleibt offen. Die Messungen erfassen kurze Kämpfe auf einem Rechner. Längere Spieltests mit unterschiedlichen Seeds, höheren Schlüsselstufen und hörbarer Audioausgabe stehen aus. Mehr Gegner erhöhen bei gleichen Belohnungen pro Abschuss den Ertrag an XP, Materialien und Bauplänen. Das Tempo des langfristigen Fortschritts bleibt zu prüfen.

## Teststand v0.2.0-dev.7

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Im Arbeitsverzeichnis und nach frischem Import bestanden je 1.519 Prüfungen aus neun Testprogrammen.

- [haven.gd](../tests/haven.gd) ergänzt 314 Prüfungen. Die Figur hat mit simulierten Maus- und Tastatureingaben alle sieben Stationen und das Portal erreicht und geöffnet. Beim anschließenden Lauf durch die Siegelgruft blieben 77 LP. Die Rückkehr brachte eine Wegmarke, acht Taler, zwei Eisen und zwei Kräuter.
- Weitere Prüfungen umfassen alle regulären Waffenmods und Ränge, Handelskurse, Lagergrenzen, die drei Trankwirkungen, Bestiarium, Trophäen, Menüfokus, das Portal zum Schlüsselsteinlauf, den Wechsel zurück nach Haven und Laden eines unabhängig gespeicherten Ebenenstarts. Separate Testdateien prüfen Autospeichern, ungültige Daten und den Profilwechsel von Format 3 auf 4.
- Sichtprüfung gerenderter Bilder von Hauptmenü, Halle, Wegweiser, Schmiede, Händler, Waffenkammer, Bestiarium, Trophäen und Segenswahl bei 1280 × 720 mit Dummy-Audio.
- [profile.gd](../tests/profile.gd) lief unter X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4 und 60-FPS-Limit mit 45 Aufwärmbildern und je 240 Messbildern bei 1280 × 720. Zwei Rundgänge mit `-- --haven` und einer vollen Kameradrehung ergaben 16,67 und 16,66 ms Median, 16,96 und 16,94 ms p95 sowie 27,70 und 21,40 ms Maximum. Ein Kontrolllauf mit `-- --large --talents --mods --key` in den Moosgärten auf +12 ergab 16,67 ms Median, 16,98 ms p95 und 25,25 ms Maximum.

Das p95-Ziel von 16,7 ms bleibt offen. Längere Spieltests zu Preisen, Beute und Trankbalance, hörbare Audiotests und Tests auf weiteren Geräten stehen aus. Mehrere Charaktere und ein gemeinsames Lager sind weiter geplant.

## Teststand v0.2.0-dev.6

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Im Arbeitsverzeichnis und nach frischem Import bestanden je 1.205 Prüfungen aus acht Testprogrammen.

- [abyss.gd](../tests/abyss.gd) ergänzt 333 Prüfungen zu den bisherigen 872. Mit simulierten Maus- und Tastatureingaben wurden auf +1 alle drei Dungeons samt Arena mit je 27 besiegten Gegnern abgeschlossen. Die Moosgärten dauerten mit Seed 20 und Zeitbonus 47,233 Sekunden Spielzeit. Es blieben 52 LP und der Schlüssel stieg auf +4. Ohne Uhr endeten die Eisengießerei mit 75 LP und das Sternenarchiv mit 8 LP, beide auf dem nächsten Schlüssel +2.
- Gesonderte Tests prüfen alle acht Modifikatoren in der Auswahl, Aufstieg bis +20, beide Zeitgrenzen, Pausen, Profilformate, fehlerhafte Rekorde, Beute, Niederlage, erneuten Start und Schutz des manuellen Speicherpunkts. Vorbereitete Arenen auf +12 prüfen alle Elitefähigkeiten, beide Lebensschwellen der drei Regenten, die Warnzeit und das Überspringen der zweiten Glutwelle.
- Sichtprüfung gerenderter Bilder von Hauptmenü, Auswahl, Kampf, Pause, Segen, Bossphasen und Ergebnis bei 1280 × 720 mit Dummy-Audio.
- [profile.gd](../tests/profile.gd) lief unter X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4 und 60-FPS-Limit mit `-- --large --talents --mods --key`. Die Moosgärten auf +12 enthielten 19 aktive Gegner, davon vier Eliten. Der Krieger hatte 16 Talente und fünf Mods am Nietensturm. Auf 45 Aufwärmbilder folgten jeweils 240 Messbilder bei 1280 × 720.
- Vor der Wiederverwendung der Splitter und der Eingangsdekoration lagen die längsten Abstände bei 36,85 und 32,15 ms im ersten Messbild. In den letzten beiden Läufen lag der Median bei 16,67 und 16,66 ms, p95 bei 17,03 und 17,01 ms und das Maximum bei 25,07 und 22,53 ms. Das erste Messbild blieb jeweils unter 20 ms. Daraus lässt sich keine generelle Verbesserung der Bildrate ableiten.

Das p95-Ziel von 16,7 ms bleibt offen. Höhere Schlüsselstufen brauchen vollständige Balancetests mit unterschiedlichen Ausrüstungen. Die kurzen Messungen decken weder die Ladezeit noch längere Spielsitzungen oder andere Geräte ab. Hörtests stehen aus.

## Teststand v0.2.0-dev.5

Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64, Zweig `prototype/retro-3d`. Im Arbeitsverzeichnis und nach frischem Import bestanden je 872 Prüfungen aus sieben Testprogrammen.

- [armory.gd](../tests/armory.gd) umfasst 350 Prüfungen. Dazu gehören die Verfügbarkeit aller 16 Baupläne über 1.000 Seeds, die Verteilung aller 10.000 möglichen Seltenheitswürfe auf Ebene 12, Ranggrenzen, ungültige Kombinationen und der Wechsel von Profilversion 1 auf 2. Die Tests verwenden isolierte Dateien.
- Ein Durchlauf über simulierte Maus- und Tastatureingaben erreichte das Portal der Siegelgruft und setzte dort einen erspielten Bauplan ein. [depths.gd](../tests/depths.gd) prüfte die garantierte Flinte nach dem ersten Regenten. Die drei großen Dungeons wurden erneut mit je 19 von 19 Abschüssen abgeschlossen.
- Vorbereitete Kampfsituationen prüften die vier Waffeneffekte, die regulären Mods, das Verkleinern und Wiederauffüllen des Magazins und die verzögerte Explosion nach Wechsel der Waffe und Entfernen der Mod.
- Gerenderte Ansichten von Hauptmenü, Arsenal mit Beispielausrüstung, Waffenvergleich, Doppelflinte im Kampf und Portal bei 1280 × 720 geprüft. Die Audioausgabe nutzte den Dummy-Treiber.
- [profile.gd](../tests/profile.gd) lief zweimal mit `-- --large --talents --mods` unter X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4 und 60-FPS-Limit bei 1280 × 720. In den Moosgärten kämpfte der Krieger mit 16 Talenten und fünf Mods am Nietensturm gegen 19 aktivierte Gegner. Nach 45 Aufwärmbildern folgten jeweils 240 Messbilder. Median 16,68 und 16,66 ms, p95 16,98 und 17,00 ms, Maximum 32,88 und 36,41 ms. Beide Läufe endeten mit drei Abschüssen und 100 LP.

Das Ziel von höchstens 16,7 ms für p95 bleibt offen. Die Messung umfasst kurze Kämpfe auf einem einzelnen Rechner. Häufigkeit und Stärke der Funde in langen Abstiegen, die hörbare Mischung, andere Plattformen und die Lesbarkeit auf kleinen Displays benötigen weitere Spieltests.

## Teststand v0.2.0-dev.4

Die sechs Testprogramme liefen unter Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64 auf `prototype/retro-3d` mit einem isolierten Datenverzeichnis. Im Projekt und nach frischem Import bestanden je 521 Prüfungen.

- [evolution.gd](../tests/evolution.gd) ergänzt 153 Prüfungen. Über simulierte Eingaben mit Maus und Tastatur besiegte der Testspieler alle acht Gegner in der Siegelgruft und erreichte das Portal mit insgesamt 105 XP. Der Test prüft Auswahl, Rückkehr aus dem Talentbaum, Niederlage, Neuverteilung, Laden nach Neuerzeugung der Hauptszene sowie Schutz bei beschädigten, geänderten und unvollständigen Dateien.
- Vorbereitete Kampfsituationen prüfen unter anderem Schrotstreuung auf sechs Meter, kritische Treffer mit wiederholtem Zufallswert, Glaskanone, Heilung, Kettenexplosionen, die Dauer von Frost und Fluchmal sowie Beschwörung, Angriff und Verschwinden eines Geists.
- Die bisherigen 368 Prüfungen betreffen die 2D-Kammer, den Kampf, Speicherpunkte, den Boss und die großen Dungeons. Alle drei großen Dungeons endeten jeweils mit 19 von 19 besiegten Gegnern und offenem Portal.
- Bei der spätesten Aktivierung des Irrlichts prüfte der bisherige Test den Seitensprung einen Physikschritt zu früh. Der Test richtet sich für Irrlicht und Prismenwächter jetzt nach der laufenden Angriffsvorbereitung. Ein gesonderter Durchlauf mit allen neun möglichen Startverzögerungen beider Gegner bestätigte Sprung, Salve und Abprallen.
- Sichtprüfung gerenderter Bilder bei 1280 × 720 für Hauptmenü, leeren und teilweise ausgebauten Talentbaum, Pause, Portal und einen vorbereiteten Kampf mit Geist. Der Audiotreiber war auf Dummy eingestellt.
- Zwei Messungen mit [profile.gd](../tests/profile.gd) und `-- --large --talents` nutzten X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4 und ein Limit von 60 FPS bei 1280 × 720. In den Moosgärten standen 19 aktive Gegner einem Charakter mit 16 Talenten und neun gesammelten Seelen gegenüber. Nach 45 Aufwärmbildern folgten jeweils 240 Bildabstände mit Dauerfeuer. Der Median betrug jeweils 16,67 ms, p95 lag bei 16,94 bzw. 16,86 ms und das Maximum bei 36,65 bzw. 36,23 ms.

Das p95-Ziel von 16,7 ms bleibt offen. Beide Läufe hatten einen Ausreißer beim ersten Messbild. Längere Balancetests der Talentkombinationen, Hörtests und Tests auf weiteren Geräten stehen aus.

## Teststand v0.2.0-dev.3

Godot 4.8.stable.mono.official.6b1d9928d unter Linux x86_64 auf `prototype/retro-3d`. Alle fünf Funktionstests liefen im Projekt und in einer separaten Kopie mit frischem Import erfolgreich. Insgesamt bestanden 368 Prüfungen.

- [expeditions.gd](../tests/expeditions.gd) prüfte die Dungeonwahl, die Erreichbarkeit aller offenen Felder, Treffer und Magazinwechsel, die sechs neuen Gegner sowie das Laden des alten und neuen Speicherformats. Diese 75 Prüfungen verwenden auch gezielt aufgestellte Gegner und vorbereitete Zustände.
- [traverse.gd](../tests/traverse.gd) spielte die drei großen Dungeons mit Seed 20 ab Ebene 1. Der Testspieler liest das Wegnetz und die sichtbaren Ziele und bewegt sich über simulierte Tastatur- und Mausereignisse. Alle drei Durchläufe endeten mit 19 von 19 besiegten Gegnern am offenen Portal. In den Moosgärten blieben 100 LP, in der Eisengießerei 78 und im Sternenarchiv 67. Die jeweils zuerst gewählte Schusswaffe war Nietensturm, Seelenlanze und Glutwerfer.
- Die übrigen 290 Prüfungen verteilen sich auf die klassische Steuerung und den Kampf (38), den Endlosabstieg (230) und die 2D-Kammer (22). Der klassische Eingabetest erreichte nach Speichern und Laden erneut Ebene 4.
- Sichtprüfung gerenderter Bilder aller drei neuen Dungeons, der Waffenansichten, Übersichtskarte, Steuerung und Dungeonwahl bei 1280 × 720. Die Audioausgabe lief über den Dummy-Treiber.
- [profile.gd](../tests/profile.gd) lief mit `-- --large` unter X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4 und 60-FPS-Limit. Nach 45 Aufwärmbildern folgten jeweils 240 Bildabstände mit 19 aktivierten Gegnern in den Moosgärten, Dauerfeuer und sechs zusätzlichen Ausbrüchen aus Blut und Fragmenten. In drei Läufen lag der Median bei 16,66–16,67 ms, p95 bei 16,91–17,12 ms und das Maximum bei 33,32–37,07 ms. Das p95-Ziel von 16,7 ms bleibt offen. Der Vergleich vor und nach der Anpassung der Wegsuche belegt keine eindeutige Verbesserung.

Offen bleiben insbesondere die Ausreißer bei der Bildzeit, die hörbare Mischung, längere Balance-Tests mit unterschiedlichen Seeds und Messungen auf weiterer Hardware. Die Raumgeometrie der drei großen Dungeons ist jeweils fest. Die Gegnerzusammensetzung und ihre Zuordnung zu den Startpunkten hängen vom Seed ab.

## Teststand v0.2.0-dev.2

Lokaler Zweig `prototype/retro-3d`, Godot 4.8.stable.mono.official.6b1d9928d, Linux x86_64. Alle 207 automatisierten Prüfungen bestanden.

- [descent.gd](../tests/descent.gd) prüfte die erste Ebene zweimal mit simulierten Maus- und Tastatureingaben. Alle 38 Prüfungen bestanden. [foundation.gd](../tests/foundation.gd) bestand 22 Prüfungen der 2D-Kammer.
- [depths.gd](../tests/depths.gd) bestand 147 Prüfungen, auch in einer separaten Kopie mit leerem Importcache. Der Eingabetest erreichte mit Seed 20 die zweite Ebene mit 66 LP vor der Heilung, besiegte dort neun Feinde und speicherte den Eintritt in Ebene 3. Nach dem Laden besiegte der Testspieler den Blutregenten und seine Begleiter mit 17 verbleibenden LP und erreichte Ebene 4.
- Separat geprüft wurden unter anderem 1.000 Kombinationen aus Seed und Ebenennummer, Pfade von den Startpunkten in allen vier Vorlagen, Angriffsmuster der drei Regenten, Sprung über den Bodenschlag, Schilde, Flugangriff, Flüche, Wirkungen der Segen und Grenzen der Effekte. Diese Tests setzen gezielt Gegnerzustände und Positionen. Der Speichertest nutzte eine eigene temporäre Datei und prüfte Ersetzen, Versionsfehler, ungültige Werte und beschädigtes JSON.
- Sichtprüfung gerenderter Bilder in 1280 × 720, darunter Steuerungshilfe, Frostgang, Aschenhallen, Bossarena, Segen und Pause mit sieben Verbesserungen. Die Audiotests verwendeten einen Dummy-Treiber.
- [profile.gd](../tests/profile.gd) maß bei 60-FPS-Limit und 1280 × 720 unter X11 mit Compatibility, Radeon RX 6600 XT und Mesa 26.2.4. Nach 45 Aufwärmbildern folgten 240 Bildabstände auf Ebene 15 mit 13 aktivierten Gegnern, bis zu 23 gleichzeitigen Feuerkugeln, Dauerfeuer und sechs zusätzlichen Ausbrüchen aus Blut und Fragmenten. In drei Läufen nach der Materialoptimierung lagen die Mediane bei 16,66–16,67 ms, p95 bei 16,91–17,04 ms und die Maxima bei 23,58–27,34 ms. Die längsten Abstände traten jeweils beim ersten Schuss mit Trümmereffekt auf. Vor der Optimierung lag das Maximum in einem Lauf bei 45,95 ms.

Das p95-Ziel von 16,7 ms bleibt offen. Ebenso fehlen längere Spielsitzungen, eine Prüfung der Schwierigkeit in hohen Ebenen mit echten Eingabegeräten, hörbare Audiotests und Messungen auf Handhelds. Der Abstieg kombiniert vier Raumvorlagen. Später sollen größere zusammenhängende Dungeons und zusätzliche Bosse folgen. Der manuelle Ebenenstand ist ein einzelner Speicherplatz. Die Haven-Profile, Export und Import sind weiterhin geplant.

## Teststand v0.2.0-dev

Ubuntu 26.04.1 x86_64, Godot 4.8.stable.mono.official.6b1d9928d, lokale Entwicklung auf `prototype/retro-3d`.

- Die 38 Prüfungen in [descent.gd](../tests/descent.gd) liefen auch nach frischem Import erfolgreich. Die Tests laden die reguläre Hauptszene und nutzen simulierte Tastatur- und Mausereignisse. Zwei Durchläufe besiegten alle acht Wächter und erreichten das Portal, einmal mit Axt und einmal mit Flinte. Der Test für Heiltränke löst den nötigen Lebensverlust direkt aus. Gegnerangriffe, Niederlage und Neustart werden separat geprüft.
- Die eigenständige 2D-Kammer besteht weitere 22 Prüfungen. Die Menüprüfungen sind nun Teil der 3D-Suite.
- Sichtprüfung gerenderter Bilder von Steuerung, beiden Gewölben, Waffen, Mündungsfeuer, Blutspuren und Pause. Audio lief für die Testläufe über den Dummy-Treiber. Die hörbare Mischung und das Spielgefühl mit physischen Eingabegeräten stehen zur Prüfung aus.
- Kurzmessung unter X11, Compatibility, Radeon RX 6600 XT, Mesa 26.2.4, Fenster 1280 × 720 und 60-FPS-Limit. Nach 45 Aufwärmbildern wurden 240 Bildabstände bei Bewegung und Schüssen erfasst. Der erste Lauf ergab 16,68 ms Median, 16,98 ms p95 und einen Ausreißer von 319,10 ms. Der letzte Lauf ergab 16,65 ms Median, 16,98 ms p95 und 22,66 ms Maximum. Das p95-Ziel von 16,7 ms bleibt offen. Der Ausreißer ließ sich in drei weiteren Läufen nicht reproduzieren.
- Beim direkten Beenden des Messskripts während eines Schusses meldete Godot eine verbliebene Audioreferenz für `blast.wav`. Der Test mit Rückkehr über das Pausemenü endete sauber. Tests auf Handhelds und weiteren Betriebssystemen stehen aus.

## Teststand v0.1.0

Getestet unter Ubuntu 26.04.1 x86_64 mit Godot 4.8.stable.mono.official.6b1d9928d. Die [Testszene mit automatisierter Eingabe](../tests/foundation.gd) lädt die eingetragene Hauptszene. Den Aufruf beschreibt die [README](../README.md).

- Der Start über `play.sh` gelang auch mit leerem Importcache. Der Snap-Befehl `godot-4` scheiterte in der Testumgebung an den Berechtigungen von `snap-confine`. Der Starter führt die vorhandene Godot-Datei direkt aus und setzt den Pfad zur mitgelieferten .NET-Laufzeit für den Prozess.
- 32 von 32 Prüfungen mit simulierten Tastatur- und Mausereignissen bestanden. Die Wegstrecke nach 60 Physiktakten betrug gerade und diagonal jeweils 112,00 Pixel. Geprüft wurden auch die vier Außenwände, Feuerschalen, ein Sarkophag, die Kamera, die einmalige Aktivierung aller drei Siegel, Rückkehr und Neustart. Ein separater Test wählte „Beenden“ per Pfeiltaste und Enter und bestätigte Prozessende mit Status 0.
- Sichtprüfung von Titelmenü, Steuerung, Kammer und überdecktem Spieler anhand gerenderter Spielbilder bei 1280 × 720. Eine anfangs verdeckende Feuerschale wird nun durchsichtig, sobald der Krieger dahintersteht. Das 1280 × 800 große Fenster verwendet eine Spielfläche von 1280 × 720 mit Balken oben und unten.
- Kurzmessung mit X11, Compatibility, Mesa llvmpipe 26.2.4, Software-Rendering und 60-FPS-Limit. Nach 45 Aufwärmbildern im Raum je 60 Bilder mit Bewegung in jede Hauptrichtung. Die 240 Zeitabstände zwischen gerenderten Bildern ergaben 16,68 ms Median, 17,48 ms p95 und 18,55 ms Maximum. Das p95-Ziel von 16,7 ms wurde dabei verfehlt. Der Softwaretreiber meldete fehlende VSync-Umschaltung. Messungen mit Hardwarebeschleunigung, Dauerbetrieb und realen Handhelds stehen aus.

## Abnahmekriterien

| Stufe | Prüfung | Erwartung |
| --- | --- | --- |
| Foundation | Frischen Projektstart ausführen und mit Maus und Tastatur das Menü bedienen | Hauptmenü erscheint, Fokus ist sichtbar, Start öffnet den Testraum, Zurück bringt ins Menü |
| Foundation | Eine Sekunde gerade und diagonal laufen, Hindernis und Außenwand anlaufen | Weglänge weicht bei voller Eingabe höchstens 5 % ab, keine Wanddurchdringung |
| Foundation | Bis an die Außengrenzen laufen und Tasten loslassen | Figur steht ohne Drift. Kamera bleibt innerhalb der Szene und folgt bei Bewegung |
| Foundation | Alle Siegel betreten, eines erneut besuchen, ins Menü zurückkehren und neu starten | Zähler steigt je Siegel einmal, meldet 3 / 3 und startet beim nächsten Besuch mit 0 / 3 |
| 3D | Axt im Trefferbereich schwingen und einmal daneben angreifen | Höchstens ein Treffer pro Ziel und Hieb. Außerhalb der Reichweite bleibt Leben unverändert |
| 3D | Wächterangriff beobachten, zurückweichen und einen weiteren Angriff beim Ausholen mit der Axt unterbrechen | Beide Aktionen verhindern den angekündigten Schaden |
| MVP | Autospeichern einschalten, Wächter besiegen, Marke aufnehmen, Siegel nutzen und Anwendung neu starten | XP für Gegner und Portal sowie genau eine Marke in Haven. Fortsetzen stellt beide wieder her |
| MVP | Zweite Expedition abschließen, anschließend in einem weiteren Versuch sterben | Bereits erspielte XP, Talente und die einmalige Marke bleiben erhalten |
| MVP | Datei absichtlich beschädigen oder höhere Schemaversion einsetzen. Schreibfehler in einem Testprofil simulieren | Meldung mit Ursache, Dateien bleiben erhalten. Bei erneutem Speicherversuch wird die Belohnung einmal übernommen |
| MVP | Vollständigen Ablauf mit Tastatur und Maus bei 1280 × 800 und 1280 × 720 spielen | Menüs, Kampf, Interaktion und Fortsetzen sind erreichbar. HUD-Text bleibt vollständig lesbar |
| Generation | Mindestens 1.000 Seeds pro Biome-Vorlagensatz automatisch prüfen und 20 Seeds zweimal erzeugen | Jeder veröffentlichte Grundriss bietet einen durchgängigen Pflichtpfad. Layouts stimmen bei gleicher Version und Seed überein. Rückfälle werden gezählt und untersucht |
| Loot | Mit festen Seeds Tabellen-, Affix- und Seltenheitsgrenzen simulieren | Gewichte summieren sich korrekt, nur zulässige Slots und Affixe erscheinen. Seltene Fälle werden zusätzlich gezielt erzwungen und geprüft |

Die Funktionsabnahme kombiniert gezielte Logikprüfungen für Daten, Zustand und Generation mit manuellen Spielsitzungen für Lesbarkeit, Timing und Eingabe. Ein erster MVP-Playtest soll nach einer kurzen Einführung einen vollständigen Abstieg in ungefähr 5–10 Minuten ermöglichen. Erfasst werden Dauer, Fehlbedienungen und beobachtete Gründe für Niederlagen. Die Prüfungen ab MVP sind geplant. Controller-Tests folgen mit der späteren Unterstützung.

## Performance

Früh mit Compatibility und einfacher Pixelgrafik arbeiten. Nur im geladenen Abschnitt simulieren. Gegner erhalten lokale Aktivierungsbereiche. Bewegungen laufen im Physiktakt, während HUD-Werte an Änderungen hängen. Profiling entscheidet über Navigation, Pooling und Rendering-Optimierungen. Für spätere Räume werden Gegneranzahl, Partikel und dynamische Lichtquellen als messbare Budgets geführt.

Pro Gerät einen wiederholbaren Lauf in gleicher Auflösung mit Warmstart, denselben Eingaben und später demselben Seed aufzeichnen. CPU- und GPU-Framezeit getrennt betrachten, Ladezeit messen, Spitzen beim Raumwechsel erfassen und Speicher nach fünf aufeinanderfolgenden Expeditionen prüfen. Für 60 FPS dient eine p95-Framezeit von höchstens 16,7 ms während des Spielens als vorläufiges Ziel. Für ein späteres 30-FPS-Limit gilt entsprechend 33,3 ms. Zusätzlich protokolliert ein mindestens 15-minütiger Handheld-Lauf Auflösung, Leistungsprofil, Netzbetrieb oder Akku, FPS und erkennbare Taktabsenkungen. Ein Speichertrend über mehrere Läufe und ungewöhnliche Einzelframes werden im Profiler untersucht. Linux, Windows und macOS erhalten Start- und Speichertests. Steam Deck und MSI Claw mit Bazzite benötigen echte Eingabe- und Leistungstests. MacBook Air M1 und ein älterer Linux-Laptop erweitern die Vergleichsbasis, sobald verfügbar.

## Risiken und Engpässe

| Risiko | Auswirkung | Gegenmaßnahme und Prüfsignal |
| --- | --- | --- |
| Zu viele frühe Systeme | Der Spielspaß lässt sich erst spät beurteilen | Eine Klasse, ein Gegner und ein fester Dungeon. Erweiterungen folgen dem abgenommenen Kampf und Loop |
| Unlesbare Angriffe auf Handhelds | Treffer wirken willkürlich | Kontur und Animation zusätzlich zur Farbe. Trefferformen und Text bei Zielauflösungen prüfen |
| Zufall erzeugt Sackgassen | Abstieg nicht abschließbar | Geprüfte Vorlagen, Pflichtpfad, geometrische Prüfung und begrenzte Wiederholungen mit Rückfallgrundriss |
| Speichern scheitert beim Austausch | Fortschritt droht verloren zu gehen | Kandidatenvalidierung, plattformspezifische Austauschtests und expliziter Wiederholungszustand |
| Crafting oder Loot dominiert die Progression | Wenige Wege sind sinnvoll | Erreichbare Gegenstandspools und Rezeptkosten anhand simulierter Fortschrittskurven und späterer Spieltests abstimmen |
| Plattform- und Hardwarezugang variiert | Leistungs- und Controller-Ziele bleiben unbestätigt | Ergebnisse pro Gerät ausweisen und zum Freigabekriterium machen |
| Content-Produktion wächst schneller als die Werkzeuge | Neue Biome kosten zunehmend Zeit | Erst wenige Vorlagen und Gegnerrollen pflegen. Bei messbarer Wiederholung datengetriebene Werkzeuge ergänzen |
| Asset- oder Namensrechte bleiben offen | Veröffentlichung verzögert sich | Eigene Platzhalter, Herkunft und Lizenzbedingungen dokumentieren, Namens- und Plattformprüfungen vor Freigabe |

Offen sind die Eingewöhnung mit physischer Tastatur und Maus, Kampfwerte, plattformspezifische Speichersemantik und verfügbare Testgeräte. Die Siegelkammer verwendet eine feste Boden- und Wandgrafik mit separat platzierten Kollisionsformen. Bei Änderungen am Grundriss müssen beide zusammen überprüft werden. Für v0.3.0 werden begehbare Flächen und Türen je Raumvorlage benötigt.
