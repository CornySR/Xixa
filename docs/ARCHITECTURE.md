# Technische Architektur

## Laufzeit und Struktur

Godot 4.8 mit GDScript und Compatibility bildet die Basis. Das Projekt läuft lokal. Szenen kommunizieren über lokale Signale und direkte Aufrufe mit klarer Zuständigkeit.

### Retro-3D-Prototyp

Auf `prototype/retro-3d` instanziiert `main.gd` für jede Ebene die Szene [descent.tscn](../scenes/crypt/descent.tscn). Sie verwaltet Gegnerzähler, Vorräte und die Menüs für Pause und Abschluss. [run.gd](../scripts/crypt/run.gd) hält den Eintrittszustand des laufenden Abstiegs. Erst bei der Wahl eines Segens werden die Werte für den nächsten Eintritt übernommen. Gegnergruppe, Grundriss, Fluch und Auswahl werden aus Seed und Ebene bestimmt. Zufall für Partikel und Fackellicht beeinflusst diese Auswahl nicht.

- Die 3D-Welt liegt in einem `SubViewport` mit halber Kantenlänge. Bei 1280 × 720 entstehen so 640 × 360 Pixel mit scharfer Vergrößerung. Waffen und HUD liegen darüber. Das Pausenmenü verarbeitet Eingaben auch im angehaltenen Szenenbaum.
- [crypt.gd](../scripts/crypt/crypt.gd) baut eine von zehn Raumvorlagen aus Quadern und Sprites auf. Säulen und Wände bestimmen die Kollisionen und die gesperrten Zellen im halben Meter großen Raster der Wegsuche. Materialien derselben Textur werden innerhalb einer Ebene geteilt.
- [dungeons.gd](../scripts/crypt/dungeons.gd) beschreibt sechs Grundrisse mit Feldern von vier Metern Kantenlänge. Die drei ursprünglichen Grundrisse messen 15 × 17 Felder. Blutkathedrale, Seuchensumpf und Knochenfestung messen 17 × 21, 21 × 17 und 19 × 19 Felder. Das HUD skaliert Kartenbild und Markierungen gemeinsam. Waagerechte Mauerabschnitte werden zu Quadern zusammengefasst. Marker definieren Eingang, Portal, Säulen, Gegnergruppen und Vorräte. Jede Gruppe erhält innerhalb desselben freien Feldes einen oder zwei Begleiter. Die Karte zeigt die Startgruppe einschließlich der später nachrückenden Gegner. Die Karte zeichnet ihren statischen Anteil einmal pro Ebene in eine Textur. Gegner, Beschwörungen und Blickrichtung werden darüber aktualisiert.
- [arsenal.gd](../scripts/crypt/arsenal.gd) verwaltet Magazine, Ladungen, Hitze und Abklingzeiten pro Waffe. Die Schrotstrahlen werden pro Ziel zusammengefasst. Die Seelenlanze schließt bereits getroffene Figuren von weiteren Strahltests desselben Schusses aus. Geschosse des Glutwerfers werden auch nach einem Waffenwechsel weiter simuliert.
- [knight.gd](../scripts/crypt/knight.gd) steuert Bewegung, Kamerablick, Waffenwechsel, Axtbogen und Nachladen. Serie und Dauerfeuer laufen im pausierbaren Physiktakt. Der erste Schuss oder die erste Tötung aktiviert das Nachrücken. Ebene 1 enthält Architektur, 2 die Spielfigur und 3 die Wächter.
- [gun_feedback.gd](../scripts/ui/gun_feedback.gd) zeichnet Waffenbewegung, Mündungsfeuer und höchstens zehn fliegende Hülsen. Die Darstellung verwendet den Rückstoß aus der Physik. Die Kamera und die Trefferstrahlen bleiben davon unabhängig. Beim Glutwerfer ändern sich auf den ersten 3,5 Metern nur Bildversatz und Größe des Geschosses.
- Schussklicks bleiben bis zu fünf Physikschritte gültig. Waffenwechsel, Pause und Nachladebeginn löschen offene Eingaben. Gleichartige Treffergeräusche werden über drei Physikschritte gebündelt. Die Tonhöhe variiert unabhängig vom Zufallsgenerator für Spielereignisse.
- [monster_moves.gd](../scripts/crypt/monster_moves.gd) steuert die zwölf Angriffe aus Monster Mayhem. [monster_fields.gd](../scripts/crypt/monster_fields.gd) verwaltet unter Hazards kurzlebige Wände, Gas, mögliche Wiederbelebungen und bis zu sechs gleichzeitig aktive Beschwörungen. Das HUD zählt zusätzliche Gegner mit, die gespeicherte Statistik zählt die ursprüngliche Gruppe. Das Portal öffnet erst, sobald beide Gruppen besiegt sind.
- Die Knochenwand prüft den Platz vor der Warnung und erneut vor dem Aufbau. Eine temporäre Kollision auf Ebene 1 sperrt Sicht, Bewegung und Schüsse. Die statische Karte bleibt unverändert. Blutspuren werden auf vergänglichen Wänden ausgelassen. Alle Kettenglieder eines Wächters verwenden dasselbe Netz über ein `MultiMesh`. Der Countdown verfolgt den jeweils nächsten Einschlag am aktuellen Standort des Spielers.
- [regional_moves.gd](../scripts/crypt/regional_moves.gd) nutzt die Zeitsteuerung von MonsterMoves und definiert die Vorbereitung der sechs regionalen Angriffe. Die Beinballiste prüft die Sicht von beiden Schussbahnen aus. Die Giftkröte speichert beim Ausholen die aktuelle Position des Spielers. Der Warnkreis verwendet den Radius der späteren Wolke.
- [bosses.gd](../scripts/crypt/bosses.gd) enthält die Kennungen und Fernangriffe der sechs Bossvarianten. Die drei Regenten teilen sich einen Bestiariumseintrag. Die drei neuen Bosse nutzen eigene Profile. Blutorgel, Faulbrut und Kreuzfeuer besitzen eigene Markierungen in der Phasenwarteschlange. Die Blutorgel behält auch mit Spiegelglas ihre freie Bahn, das Kreuzfeuer liest die Schussrichtung unmittelbar aus der Vorschau.
- [skeleton.gd](../scripts/crypt/skeleton.gd) enthält 35 Gegnerprofile mit Animationsbogen, Lebenspunkten, Tempo, Reichweite, Angriffszeiten und Größe. Bei blockierter Sichtlinie sucht der Gegner einen Weg über `AStarGrid2D`. Die Pixelgrafik dreht sich um die Hochachse zur Kamera. Routen werden wiederverwendet, solange die Figur ihnen folgt und das Ziel nahe am letzten Wegziel bleibt. Die Startaufstellung umfasst in den großen Dungeons 48 Gegner, sonst höchstens 23. [descent.gd](../scripts/crypt/descent.gd) alarmiert bis zu zwei der nächsten inaktiven Gegner. Das Intervall beträgt 0,6 Sekunden und sinkt in großen Dungeons nach dem ersten Schuss auf 0,4 Sekunden. Das gilt bis zu sieben aktiven Gegnern im großen oder fünf im kleinen Raum. Sichtkontakt und Treffer wecken zusätzliche Gegner unabhängig davon. Im großen Dungeon gilt ab zwei aktiven Gegnern ein Suchradius von 22 Metern. Die letzten sieben bzw. fünf Gegner werden unabhängig von der Entfernung aktiv.
- [director.gd](../scripts/crypt/director.gd) steuert den Nachschub im pausierbaren Physiktakt der Ebene. Nach den ersten drei Abschüssen liegen die regulären Schwellen jeweils sechs Abschüsse auseinander. Jeder reguläre Abschuss erhöht den Tempowert um eins bis höchstens sechs. Er fällt um 0,68 je Sekunde. Ab einem Wert von drei sinkt die Mindestpause vor der nächsten Ankündigung von 2,9 auf eine Sekunde.
- Der Director nutzt freie Vier-Meter-Felder aus [dungeons.gd](../scripts/crypt/dungeons.gd). Er bevorzugt Positionen in Blickrichtung und prüft freie Sicht, belegte Kapseln und Mindestabstände. Jeder Trupp umfasst höchstens vier Gegner. Ankündigung und Ankunft prüfen die Zahl der Aktiven. Der Director ergänzt höchstens bis zu zwölf gleichzeitig aktive Gegner, davon höchstens acht aus der regulären Reserve. Sichtkontakt, Treffer und Beschwörungen können die Gesamtzahl weiter erhöhen. Die Markierungen stehen mindestens sieben Meter entfernt. Nach 1,6 Sekunden müssen am Ziel noch 5,5 Meter Abstand vorhanden sein. Blockierte Plätze bleiben im Vorrat. Eintreffende Gegner starten mit 0,7 Sekunden Erholung.
- [ritual.gd](../scripts/crypt/ritual.gd) bestimmt Ereignis und Beute aus Ebene, Region und Startwert. Ein eigener Zufallsgenerator steuert die Aufstellung der Trupps. Das Ereignis verwendet die gleichen Ankunftsprüfungen. [visitors.gd](../scripts/crypt/visitors.gd) verwaltet die drei besonderen Profile, den Fluchtweg des Goblins und die Salven des Rissfürsten. Diese Gegner sind außerhalb der regulären Artenliste und des Bestiariums angesiedelt.
- Das Ausgangsportal prüft die komplette reguläre Zahl einschließlich Reserve, die Zahl lebender Beschwörungen, den Status des Ereignisses und dessen verbliebene Gegner. Ein ungenutzter Altar verschwindet beim Öffnen. Die Flucht des Goblins verringert nur den HUD-Zielwert. Sie löst weder Beute noch einen Abschuss aus.
- `has_fired` schaltet Sprint, seitliche Annäherung und Positionswechsel für den Rest der Ebene frei. Das Ergebnis des vorhandenen Sichttests zur Wegfindung steuert die Annäherung. Der Schildbruch gilt bis zum Tod des Gegners, selbst wenn ihn ein Orakel heilt.
- [hazards.gd](../scripts/crypt/hazards.gd) prüft den Weg von bis zu 96 gegnerischen Geschossen pro Physikschritt mit Segmenten gegen Architektur und Spieler. Verschwundene Projektile werden in derselben Ebene wiederverwendet. Textur, Farbe, Größe, Richtung, Abpraller und Netzwirkung werden pro Schuss gesetzt. Bei knappen Plätzen bleibt ein verkleinerter Fächer um die Zielrichtung zentriert. Das System verwaltet auch die Bodenrune. Der letzte besiegte Gegner räumt alle verbliebenen Gefahren ab.
- [remains.gd](../scripts/crypt/remains.gd) platziert Blutflecken auf getroffenen Flächen, erzeugt Partikeleffekte und lässt Fragmente über die Physik auslaufen. Oberhalb von 96 Flecken oder 42 Fragmenten wird jeweils das älteste Element freigegeben. Beim Öffnen eines Menüs frieren bewegliche Fragmente ein und erhalten nach dem ersten Physikschritt beim Fortsetzen ihre Geschwindigkeiten zurück.

### Charakter und Talentbaum

[main.gd](../scripts/app/main.gd) hält ein [Profil](../scripts/progression/profile.gd) über Ebenenwechsel, Niederlagen und Neustarts des Abstiegs hinweg. [character.gd](../scripts/progression/character.gd) definiert die vier Pfade, Voraussetzungen und XP-Schwellen. Das [Talentmenü](../scripts/ui/talents.gd) pausiert den Szenenbaum und stellt beim Schließen den vorherigen Pausenzustand und Fokus wieder her.

[skill_effects.gd](../scripts/progression/skill_effects.gd) gehört jeweils einer Ebene. Der Knoten wertet Waffentreffer, kritische Treffer und Todesereignisse aus. Kettenreaktionen lösen pro Physikschritt höchstens drei Explosionen aus. Der einzelne Geisterbegleiter nutzt den Animationsbogen des besiegten Gegners. Sein Blitz prüft vor dem Treffer die Sichtlinie. Beim Ebenenwechsel verfallen Begleiter und ausstehende Explosionen.

Das Profil liest beim Start `user://character.v1.json`, sofern vorhanden. Erst nach Wahl von **Autospeichern einschalten** schreibt es Änderungen bei der Auswahl von Talenten oder Mods, beim Öffnen von Menüs, am Portal, bei Niederlage und beim regulären Beenden. Ausschalten sichert ein letztes Mal. Ein abrupter Prozessabbruch kann Fortschritt seit dem letzten Schreibvorgang kosten.

| Feld | Inhalt |
| --- | --- |
| `version` | Ganzzahl 5. Versionen 1 bis 3 starten mit leeren Haven-Daten. Versionen 1 und 2 starten mit leeren Rekorden. Bei Version 1 ist auch das Arsenal zunächst leer. |
| `xp` | Ganzzahl von 0 bis 3800. Stufe und verfügbare Punkte werden daraus abgeleitet. |
| `chosen` | Bis zu 16 eindeutige Talentkennungen in Lernreihenfolge |
| `souls` | 0 bis 9, nur mit Seelenernte größer als 0. Beim Neuverteilen auf 0 gesetzt. |
| `armory.grades` | Kennung auf besten gefundenen Rang. 0 bis 3 bei normalen Mods, 4 bis 6 bei den vier besonderen Bauplänen. |
| `armory.equipped` | Vier Listen in Waffenreihenfolge ohne Axt. Pro Liste fünf Kennungen für Lauf, Magazin, Munition, Energiekern und legendären Effekt. Ein leerer String kennzeichnet einen freien Platz. |
| `records` | Sechs Listen mit jeweils 20 Ganzzahlen. Versionen 3 und 4 erwarten genau drei Listen. Der Lader ergänzt die neuen Routen mit offenen Stufen. −1 für offen, 0 für einen Sieg ohne Uhr, 1 bis 86.400.000 für die beste Zeit in Millisekunden. |
| `haven.coins`, `haven.iron`, `haven.herbs` | Ganzzahlige Vorräte von 0 bis 999.999.999 |
| `haven.stock`, `haven.belt` | Drei Trankbestände mit je 0 bis 9 Einheiten und ausgewählter Index 0 bis 2 |
| `haven.slain`, `haven.deepest` | Bekannte Gegnerkennungen mit positiver Abschusszahl und höchste abgeschlossene Ebene im normalen Abstieg |
| `haven.token` | Wegmarke. 0 steht für unentdeckt, 1 für mitgeführt und 2 für ausgestellt. |
| `autosave` | Wahrheitswert für die automatische Speicherung |

Der Lader prüft Typen und Grenzen und spielt die Auswahl mit denselben Regeln wie im Talentbaum nach. Dateien über 8 KiB, ungültige Daten, externe Änderungen und vorhandene `.tmp`-Dateien sperren das Schreiben. Vor dem Austausch liest und vergleicht das Profil den temporären Stand im selben Verzeichnis. Ein manueller Ebenenstart bleibt unabhängig. Glaskanone begrenzt beim Eintritt das aktuelle Leben auf das verringerte Maximum.

### Beute und Waffenmods

[armory.gd](../scripts/progression/armory.gd) enthält Katalog, Seltenheitsgrenzen und Werte für die 16 Baupläne. Die Auswahl hängt vom Seed, der Ebene, dem Gegnerzähler, der Bossrolle und der bestehenden Sammlung ab. Der Generator für Beute ist unabhängig von Trefferwürfen und Grafik. Es entstehen keine Gegenstandsknoten in der Spielwelt. Pro Kennung wird nur der höchste erreichte Rang gehalten.

[workshop.gd](../scripts/ui/workshop.gd) und das Talentmenü nutzen dieselbe Pausenlogik. Der Lader prüft Ränge, Besitz, Waffe und Platz auch bei automatisch gesicherten Profilen. Der nächste aktivierte Speichervorgang schreibt Format 5. Spielversionen bis einschließlich v0.2.0-dev.10 können das aktualisierte Profil nicht lesen. Der Dateiname bleibt erhalten.

Beim Wechsel einer Mod erhält die Waffe ein neues Wörterbuch mit den aktiven Effekten. [arsenal.gd](../scripts/crypt/arsenal.gd) übergibt die beim Schuss gültigen Werte, die Startposition und die Information, ob es der letzte Schuss im Magazin war, als Zustand an Glutgeschosse. Eine kleinere Magazingrenze begrenzt die aktuelle Füllung sofort. Vergrößern löst keine kostenlose Nachladung aus. Ein Schuss merkt sich vor dem ersten Treffer, ob er der letzte im Magazin war. So behält jeder getroffene Gegner denselben Schlussakkord-Bonus, auch wenn ein Abschuss während der Schadensberechnung Dauerfeuer auslöst und die beiden konventionellen Magazine füllt.

Pro Physiktakt verarbeitet `Arsenal.tick` Abkühlung und Regeneration unabhängig von der ausgewählten Waffe. `rounds` enthält ganze Schüsse, `recovery` den Anteil der nächsten Ladung. Beim Erreichen der Kapazität verfällt überschüssiger Fortschritt. Änderungen der Ladezeit wirken auf den weiteren Zuwachs. Der Anteil bleibt beim Wechsel einer Mod erhalten, solange der Speicher noch Platz hat. Das HUD rechnet für die Lanze mit 25 Energie je Schuss. Der Ebenenstart setzt alle Waffen auf volle Kapazität und Hitze auf null.

`SkillEffects.strike` vergibt für direkte Abschüsse eine Sekunde Ladefortschritt beim Glutwerfer. Die Zuordnung beruht auf der Schadensquelle. Einschläge behalten auch nach einem Waffenwechsel ihre Kennzeichnung als Explosion. Sekundärtreffer laufen direkt über `wound` und erzeugen keinen Ladebonus.

Blitze und Splitter prüfen Sichtlinien gegen die Architektur. Splitter lösen keine eigenen Splitter aus. Verzögerte Detonationen des Glutwerfers laufen in derselben begrenzten Warteschlange wie Talentexplosionen. [weapon_art.gd](../scripts/ui/weapon_art.gd) zeichnet die Verzierungen der vier besonderen Varianten im Arsenal und im HUD.

### Schlüsselsteine

[keystones.gd](../scripts/progression/keystones.gd) leitet die höchste verfügbare Stufe aus allen abgeschlossenen Stufen und ihren Zeitboni ab. Der beste Sieg je Dungeon bestimmt den Siegelrang. Für jeden der drei Effekte zählt der höhere Rang der zugehörigen zwei Routen. So braucht die Datei keine zusätzlichen Werte für Freischaltungen. Beim Lesen prüft das Profil in aufsteigender Reihenfolge, ob die gespeicherten Sprünge möglich waren. Langsamere Wiederholungen lassen den Rekord bestehen.

[keystone_menu.gd](../scripts/ui/keystone_menu.gd) erstellt eine Vorschau mit einem neuen Seed beim Öffnen. Dieselbe Instanz von `Run` startet den Lauf und wechselt nach dem Segen in die Arena. Ein direkter Neustart übernimmt Seed, Route, Stufe und Zeitoption in eine neue Instanz. Die Uhr zählt aktive Physikschritte, pausiert bei allen Menüs und endet am zweiten Portal. Der Abschluss vergibt die Belohnung einmalig. [checkpoint.gd](../scripts/crypt/checkpoint.gd) lehnt Schlüsselsteinläufe auch bei bestätigtem Ersetzen ab.

[elite.gd](../scripts/crypt/elite.gd) ergänzt ausgewählte Gegner um genau eine Fähigkeit und eine geteilte Kronentextur. Bosse und Pulverbalge behalten ihre eigenen Mechaniken. Bei den Lebensschwellen reiht der Boss Angriffe in [hazards.gd](../scripts/crypt/hazards.gd) ein. Dort laufen die Warnungen, Geschossbewegungen, bis zu zwölf zusätzliche Bodenmarkierungen und die Glutwelle. Die letzte Tötung entfernt auch vorbereitete Angriffe. [remains.gd](../scripts/crypt/remains.gd) verwendet pro Raum zwei gemeinsame Kollisionsformen und zwei Splitternetze. Die Eingangsszene verwendet die gleichen Texturen und Netze ohne bewegliche Physikkörper.

### Xixa Haven

[main.gd](../scripts/app/main.gd) wechselt zwischen Menü, [Haven](../scenes/haven/haven.tscn) und Kampf. Das lokale Charakterprofil bleibt dabei im Hauptknoten. Das Portal startet dieselben Läufe wie das Hauptmenü. Die Rückkehr beendet den aktuellen Lauf und lässt den manuellen Speicherpunkt stehen.

[hall.gd](../scripts/haven/hall.gd) gruppiert die unbeweglichen Bauteile je Material als `MultiMesh`. Separate Kollisionskörper begrenzen Wände, Säulen und Stationen. Das Bild entsteht wie im Dungeon in einem 640 × 360 Pixel großen SubViewport. [haven.gd](../scripts/haven/haven.gd) steuert Blick, Bewegung und die Auswahl der nächstgelegenen Station vor der Figur bis 3,25 Meter Entfernung. [stations.gd](../scripts/haven/stations.gd) liefert Positionen, Farben, Namen und Pixelmuster für die Halle und den [Wegweiser](../scripts/haven/guide.gd). Direkte Auswahl und Annäherung nutzen dieselben Aktionen. Das Öffnen eines Menüs sperrt die Bewegung.

[haven_data.gd](../scripts/progression/haven_data.gd) verwaltet Vorräte, Abschüsse, Rezeptkosten und den dreistufigen Zustand der Wegmarke. Jede Transaktion prüft Bestand und Kapazität. Die Schmiede verbessert vorhandene Baupläne über `Armory.collect`, sodass ausgerüstete Mods sofort den neuen Rang verwenden. Trophäen werden aus den Profilwerten abgeleitet. Ist Autospeichern aktiv, sichern Handel, Herstellung, Gürtelauswahl, Trankverbrauch und Rückkehr nach Haven zusätzlich den aktuellen Charakter. Verbleibende Wirkzeit und die Nutzung pro Raum gehören zur Spielfigur der jeweiligen Ebene. Das Laden des Ebenenstarts nimmt die aktuellen Vorräte des Charakters.

### Speicherpunkt des Endlosabstiegs

[checkpoint.gd](../scripts/crypt/checkpoint.gd) schreibt nach manueller Auswahl eine JSON-Datei nach `user://descent.v1.json`. Das Format ist vom Charakterprofil mit Haven-Daten getrennt.

| Feld | Inhalt |
| --- | --- |
| `version` | Ganzzahl 5. Versionen 1 bis 4 bleiben lesbar. |
| `seed`, `depth`, `slain` | Seed des Abstiegs, aktuelle Ebene ab 1 und Anzahl besiegter Feinde auf abgeschlossenen Ebenen |
| `life`, `slot` | LP bei Eintritt, aktive Waffe als 0 für Axt, 1 für Flinte, 2 für Nietensturm, 3 für Seelenlanze oder 4 für Glutwerfer |
| `entry`, `cache` | Ursprünglicher Startgrundriss als 0 oder 4 bis 9 sowie Wahrheitswert für Pulverkammer am Ebenenstart |
| `legacy_floor` | Ältere Speicherpunkte behalten beim Laden und erneuten Sichern die bisherige Raum- und Bosswahl. Der nächste Segen setzt dieses Kennzeichen zurück. |
| `ranks`, `ward` | Wörterbuch aus Segenskennung und Rang sowie Wahrheitswert für das aktive Schutzsiegel |

Der Dateiname bleibt gleich. Beim Laden von Version 1 ergänzt der Lader die klassische Route. In Version 1 und 2 prüft er die historischen Obergrenzen für Abschüsse und Vorräte. Die alten Vorratswerte entfallen anschließend. Alle Waffen beginnen geladen. Die Formate 3 und 4 erlauben bis zu 48 Abschüsse pro abgeschlossener Ebene. Format 5 erlaubt bis zu 112. Bei `legacy_floor` bleibt die Reserve für den gespeicherten alten Einstieg aus. Nachschub und Altar werden beim Start einer Ebene neu aufgebaut. Von früheren Durchläufen übernommene Abschusszahlen behalten ihre Gültigkeit. Die Gegnergruppen folgen der aktuellen Spielfassung. Die Datei ändert sich erst beim bestätigten Speichern.

Der Lader prüft Dateigröße, Version, Datentypen, Grenzen und die Plausibilität der Ränge. Zum Ersetzen eines lesbaren Stands fordert die Pause eine erneute Bestätigung an. Ein ungültiger Stand bleibt gesperrt. Vor dem Austausch wird die gleichnamige Datei mit Endung `.tmp` im selben Verzeichnis geschrieben, geschlossen, erneut gelesen und geprüft. Liegt dort bereits eine temporäre Datei, bricht der Vorgang ab. Der abschließende Austausch verwendet `DirAccess.rename_absolute`. Die Prüfung auf Stromausfallsicherheit für alle Plattformen steht aus.

### Frühere 2D-Foundation auf main

Die Hauptszene hält das Menü in einem eigenen `CanvasLayer` und erzeugt die Siegelkammer pro Besuch neu. Der Raum meldet den Rückkehrwunsch an die Hauptszene. Beim Verlassen gibt Godot die Raumszene samt Siegelzustand frei.

Der Krieger ist ein `CharacterBody2D` mit einer kreisförmigen Kollisionsfläche an den Füßen. `Input.get_vector` begrenzt die Länge des Bewegungsvektors. `move_and_slide` verarbeitet die Bewegung im Physiktakt. Die Laufanimation folgt der tatsächlichen Bewegung. Die Kamera übernimmt die Grenzen aus der Raumtextur. Die Darstellung nutzt 1280 × 720 als Basis mit festem Seitenverhältnis.

Wände, Sarkophage und Feuerschalen sind statische Hindernisse auf Physikebene 1. Siegel und Sichtbereiche der Feuerschalen reagieren auf den Spieler auf Ebene 2. Tiefensortierung nach Y und durchsichtige Feuerschalen halten die Figur erkennbar. Jedes Siegel sendet beim Betreten ein Signal. Die Kammer zählt jedes Signal einmal und aktualisiert das HUD.

### Ursprünglicher 2D-Projektentwurf bis zum MVP

```text
project.godot
scenes/
  app/main.tscn
  ui/main_menu.tscn
  ui/expedition_hud.tscn         # MVP
  world/foundation_room.tscn
  world/brazier.tscn
  world/flame.tscn
  world/seal.tscn
  world/haven.tscn              # MVP
  world/catacomb_trial.tscn     # MVP
  actors/player.tscn
  actors/grave_warden.tscn      # MVP
scripts/
  app/                 # Szenenwechsel und Sitzungszustand
  actors/              # Eingabe, Bewegung und Gegnerzustände
  combat/              # Treffer, Attribute und Fähigkeiten
  world/               # Interaktion, Rückkehr und später Generation
  progression/         # XP, Stufe und Expeditionsergebnis
  persistence/         # Kodierung, Validierung und Schreiben
  ui/                  # Fokus und Darstellung des Zustands
data/
  actors/
  abilities/
  items/
  dungeons/
assets/
  actors/
  world/
  ui/
tests/
  foundation.gd
docs/
```

Der Baum beschreibt Foundation und MVP. Spätere Dateien entstehen mit ihren Funktionen. Der Hauptknoten startet das Menü und hält den aktiven Profilzustand beim Wechsel zwischen Haven und Dungeon. Ein globaler Dienst ist erst nötig, wenn mehrere unabhängige Einstiegspunkte denselben Dienst brauchen. Spielerszene und Wächter steuern Bewegung als jeweils eigene Physikfiguren. Die Kamera folgt dem Spieler mit Raumgrenzen. Wände, Figuren, Trefferflächen und Interaktionen werden über getrennte Physikebenen ausgewertet. Texturen und Animationen lesen Figurenzustand. HUD und Menü lesen Werte und lösen Aktionen aus.

Der weitere MVP-Ausbau orientiert sich am 3D-Prototyp. Die genauen Belegungen für aktive Fähigkeiten und Interaktionen werden im Spieltest ermittelt.

Statische Regeln und Inhalte liegen in typisierten Godot Resources mit stabilen IDs. Ein Gegner-Profil enthält beispielsweise Leben, Reichweite, Vorwarnzeit und XP. Gegenstände definieren Slot, Rang und zulässige Affixe. Eine spätere Gegenstandsinstanz speichert eigene ID, Definitions-ID und ausgewürfelte Werte. Laufzeitstatus wird separat gehalten, damit gemeinsam genutzte Definitionen unabhängig von einzelnen Instanzen bleiben. JSON dient dem Spielstand. Die UI erhält Werte wie aktuelle und maximale LP über Änderungsereignisse.

## Dungeon-Generierung ab v0.3.0

1. Seed, Generatorversion und Gebiet bestimmen die Raumwahl. Separate Zufallsströme für Layout, Begegnungen und Beute halten das Layout bei Änderungen am Loot reproduzierbar.
2. Erzeuge zuerst einen verbundenen Graphen mit Eingang, Hauptpfad, Boss und Rückkehr. Hänge optionale Äste an freie Anschlüsse.
3. Platziere Vorlagen im Raster. Prüfe Türtyp, gegenüberliegende Ausrichtung, Raumgrenzen und Überlappungen. Dekoration folgt nach festen Kollisionsflächen.
4. Prüfe vom Start aus zunächst den Graphen anhand des Fortschrittszustands und anschließend die Durchgänge anhand begehbarer Felder und Figurengröße. Pflichtschlüssel müssen vor der zugehörigen Sperre erreichbar sein. Rückkehr muss nach Bosssieg erreichbar sein.
5. Begrenze Neuanläufe auf zunächst acht. Scheitern sie, lade einen geprüften, festen Grundriss und protokolliere Seed, Version und Fehlergrund. Der Rückfallgrundriss muss dieselben Fortschrittsregeln erfüllen.

Reproduzierbarkeit bezieht sich auf dieselbe Generatorversion und dieselben Vorlagendaten. Spätere aktive Laufspielstände benötigen zusätzlich ein persistiertes Layout oder eine passende alte Version.

## Entwurf für spätere Haven-Spielstände

Für Haven ist ein eigener Charakterplatz unter `user://saves/` geplant. Die folgende frühe Vorlage muss vor Einführung mit dem aktiven Charakterprofil zusammengeführt werden.

```json
{
  "schema_version": 1,
  "character_id": "slot-1",
  "class_id": "warrior",
  "xp": 25,
  "collected_item_ids": ["bronze_waymark"]
}
```

Stufe ist aus XP ableitbar. Das Spielformat speichert einen Haven-Stand. In-Dungeon-Leben, Position und ausstehende Belohnungen bleiben Laufzeitdaten. Rückkehr bildet einen Kandidatenstand mit allen Gewinnen und prüft Version, Typen, Wertebereiche und bekannte IDs. Neue Profile werden beim bewussten Start aus dem Menü angelegt. Eine vorhandene Datei besitzt Vorrang beim Start.

Schreibe den Kandidaten in eine temporäre Datei im selben Verzeichnis, schließe sie, lies sie zur Prüfung wieder ein und ersetze erst danach den gültigen Stand durch eine für die Zielplattform geprüfte atomare Dateierneuerung. Ein fehlgeschlagener Austausch lässt die letzte gültige Datei bestehen. Der Menüfluss meldet Schreibfehler und ermöglicht den erneuten Versuch aus dem gehaltenen Kandidaten. Belohnungen sind bis zum erfolgreichen Austausch einmalig ausstehend und werden auch bei Wiederholung nur einmal angewandt. Eine beschädigte oder neuere Datei bleibt erhalten und löst eine verständliche Meldung aus. Ein regulärer Spielstart darf sie nicht überschreiben. Sichtbare Menüzustände verhindern parallele Speichervorgänge. Stromausfallsicherheit ist ein eigener plattformspezifischer Prüfpunkt.

Später kommen mehrere Slots, profilweite Rekorde, ein gemeinsames Lager sowie manueller Export, Import und Backups hinzu. Migrationen validieren schrittweise von Version zu Version. Import validiert vor Übernahme und fordert bei Überschreiben ausdrückliche Zustimmung. Export erzeugt eine vom Spieler ausgewählte Kopie.
