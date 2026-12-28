# Umsetzung, Abnahme und Risiken

## Reihenfolge

1. **Foundation starten.** Godot-Version festlegen, Compatibility-Projekt und Eingabeaktionen anlegen. Hauptmenü mit sichtbarem Fokus und Wechsel in den Testraum bauen.
2. **Bewegung absichern.** Spieler, Kamera und Testraum mit Außenwänden und Innenhindernis zusammenführen. Tastatur und Gamepad prüfen. Foundation nach bestandener Abnahme als v0.1.0 erfassen.
3. **Kampf isolieren.** Im Testraum Standardhieb, Schildstoß, Ressource, Wächterzustände und Trefferanzeige abstimmen. Erst bei verständlichem Ausweichen und Unterbrechen den Dungeon verbinden.
4. **Expedition schließen.** Haven, drei feste Räume, Wächter, Beute, Siegel und Rückkehr verbinden. XP und Fund erst beim sicheren Abschluss verbuchen.
5. **Persistenz vervollständigen.** JSON v1, Validierung, Speicheraustausch, Fehlermeldungen, Neustart und Fortsetzen umsetzen. Anschließend den MVP auf Desktop und verfügbarer Handheld-Hardware abnehmen.
6. **Dungeon variieren.** Aus den drei bestehenden Räumen Vorlagen ableiten. Graph, Platzierung und Erreichbarkeitsprüfung vor weiteren Varianten und einem Boss abnehmen.

Jeder Schritt erhält einen überprüfbaren Git-Änderungssatz und einen Changelog-Eintrag, sobald sich das Produktverhalten ändert. Relevante Entscheidungen werden bei den zuständigen Dokumenten festgehalten. Testprotokolle nennen Revision, Godot-Version, Plattform, Eingabegerät und Ergebnis.

## Abnahmekriterien

| Stufe | Prüfung | Erwartung |
| --- | --- | --- |
| Foundation | Frischen Projektstart ausführen und mit Maus, Tastatur und Gamepad das Menü bedienen | Hauptmenü erscheint, Fokus ist sichtbar, Start öffnet den Testraum, Zurück bringt ins Menü |
| Foundation | Eine Sekunde gerade und diagonal laufen, Hindernis und Außenwand anlaufen | Weglänge weicht bei voller Eingabe höchstens 5 % ab, keine Wanddurchdringung |
| Foundation | Gamepad-Stick loslassen und bis an die Außengrenzen laufen | Figur steht ohne Drift. Kamera bleibt innerhalb der Szene und folgt bei Bewegung |
| MVP | Standardhieb im Trefferbereich auslösen und einmal daneben angreifen | Höchstens ein Treffer pro Ziel und Hieb. Außerhalb der Reichweite bleibt Leben unverändert |
| MVP | Wächterangriff beobachten, aus dem Winkel laufen, dann erneut mit Schildstoß unterbrechen | Telegraph ist erkennbar. Ausweichen und Unterbrechen verhindern Schaden. Schildstoß kostet 20 Punkte und kann vor zwei Sekunden sowie bei zu wenig Ressource nicht erneut ausgelöst werden |
| MVP | Wächter besiegen, Marke aufnehmen, Siegel nutzen und Anwendung neu starten | 25 XP und genau eine Marke in Haven. Fortsetzen stellt beide wieder her |
| MVP | Zweite Expedition abschließen, anschließend in einem weiteren Versuch sterben | Zweiter Erfolg ergibt 50 XP, Stufe 2 und weiterhin eine Marke. Tod stellt den persistenten Haven-Stand wieder her |
| MVP | Datei absichtlich beschädigen oder höhere Schemaversion einsetzen. Schreibfehler in einem Testprofil simulieren | Meldung mit Ursache, Dateien bleiben erhalten. Bei erneutem Speicherversuch wird die Belohnung einmal übernommen |
| MVP | Vollständigen Ablauf mit Gamepad bei 1280 × 800 und Tastatur bei 1280 × 720 spielen | Menüs, Kampf, Interaktion und Fortsetzen sind erreichbar. HUD-Text bleibt vollständig lesbar |
| Generation | Mindestens 1.000 Seeds pro Biome-Vorlagensatz automatisch prüfen und 20 Seeds zweimal erzeugen | Jeder veröffentlichte Grundriss bietet einen durchgängigen Pflichtpfad. Layouts stimmen bei gleicher Version und Seed überein. Rückfälle werden gezählt und untersucht |
| Loot | Mit festen Seeds Tabellen-, Affix- und Seltenheitsgrenzen simulieren | Gewichte summieren sich korrekt, nur zulässige Slots und Affixe erscheinen. Seltene Fälle werden zusätzlich gezielt erzwungen und geprüft |

Die Funktionsabnahme kombiniert gezielte Logikprüfungen für Daten, Zustand und Generation mit manuellen Spielsitzungen für Lesbarkeit, Timing und Eingabe. Ein erster Playtest soll nach einer kurzen Einführung einen vollständigen Abstieg in ungefähr 5–10 Minuten ermöglichen. Erfasst werden Dauer, Fehlbedienungen und beobachtete Gründe für Niederlagen. Die Tabelle definiert geplante Prüfungen. Es liegen noch keine Laufzeit-, Hardware- oder Plattformtestergebnisse vor.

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

Offen bleiben Godot-Unterversion, tatsächliche Tastenbelegung nach Eingabetest, Kampfwerte, plattformspezifische Speichersemantik und verfügbare Testgeräte. Technische Schulden und konkrete Fehler werden ab Implementierungsbeginn im Projekt dokumentiert.
