# Umsetzung, Abnahme und Risiken

## Reihenfolge

1. **Foundation starten.** Godot-Version festlegen, Compatibility-Projekt und Eingabeaktionen anlegen. Hauptmenü mit sichtbarem Fokus und Wechsel in den Testraum bauen.
2. **Bewegung absichern.** Spieler, Kamera und Testraum mit Außenwänden und Innenhindernissen zusammenführen. Tastatur und Maus prüfen. Foundation nach bestandener Abnahme als v0.1.0 erfassen.
3. **Kampf isolieren.** Im 3D-Prototyp Axt, Flinte, Wächterzustände, Nachladen und Trefferanzeige abstimmen. Ausweichen und Unterbrechen im Nahkampf prüfen.
4. **Expedition schließen.** Haven, Katakomben, Beute, Siegel und Rückkehr verbinden. XP und Fund erst beim sicheren Abschluss verbuchen.
5. **Persistenz vervollständigen.** JSON v1, Validierung, Speicheraustausch, Fehlermeldungen, Neustart und Fortsetzen umsetzen. Anschließend den MVP auf Desktop und verfügbarer Handheld-Hardware abnehmen.
6. **Dungeon variieren.** Aus den drei bestehenden Räumen Vorlagen ableiten. Graph, Platzierung und Erreichbarkeitsprüfung vor weiteren Varianten und einem Boss abnehmen.

Jeder Schritt erhält einen überprüfbaren Git-Änderungssatz und einen Changelog-Eintrag, sobald sich das Produktverhalten ändert. Relevante Entscheidungen werden bei den zuständigen Dokumenten festgehalten. Testprotokolle nennen Revision, Godot-Version, Plattform, Eingabegerät und Ergebnis.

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
| MVP | Wächter besiegen, Marke aufnehmen, Siegel nutzen und Anwendung neu starten | 25 XP und genau eine Marke in Haven. Fortsetzen stellt beide wieder her |
| MVP | Zweite Expedition abschließen, anschließend in einem weiteren Versuch sterben | Zweiter Erfolg ergibt 50 XP, Stufe 2 und weiterhin eine Marke. Tod stellt den persistenten Haven-Stand wieder her |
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
