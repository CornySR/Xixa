# Game Design Document

**Xixa: The Endless Descent** · Stand v0.1.0 und Zielbild · Offline-Action-RPG, Dungeon-Crawler und Roguelite für Einzelspieler

## Spielerlebnis

Eine Expedition soll drei Entscheidungen erzeugen. Welche Vorbereitung passt zum nächsten Abschnitt? Welches Risiko lohnt sich unterwegs? Welcher Fund verändert den nächsten Versuch? Gegner zeigen ihre Absichten vor dem Treffer. Funde erschließen Spielweisen, etwa eine Öffnung nach einem gelungenen Unterbrechungsangriff. Fortschritt geschieht lokal im eigenen Tempo. Das Spiel ist als kostenloses Open-Source-Projekt ohne Mikrotransaktionen, Onlinepflicht oder zeitlich befristete Belohnungen vorgesehen.

## Welt und Geschichte

In Xixa wurden Wege traditionell mit Klang vermessen. Straßenmeister beklopften Grenzsteine und zeichneten auf, aus welcher Richtung das Echo zurückkehrte. Eines Winters antwortete unter mehreren Städten derselbe tiefe Ton. Wasser versickerte bergauf, und Brunnen gaben Stimmen aus verlassenen Häusern wieder. Über einem dieser Schächte bauten Vermesser und Handwerker einen Zufluchtsort. Er heißt vorläufig **Xixa Haven**.

Die ersten Schichten enthalten Reste der Sohlenschreiber. Sie drückten Ortsnamen in feuchten Stein und legten damit fest, welche Wege sich bei einer Erschütterung wieder öffnen sollten. Ihre Nachfolger verwendeten das Verfahren, um versunkene Viertel mit Lebensmitteln zu versorgen. In dieselben Register gelangten jedoch verschiedene Fassungen derselben Orte. Einige Wege schließen sich seitdem nur kurz, andere führen in einen älteren Zustand zurück. Wer die ältesten Schichten angelegt hat und ob sie je einen Boden hatten, bleibt offen.

Der Krieger trägt einen geborstenen Vermesserring aus Haven. Er kann die Zeichen an den Rückkehrsiegeln lesen. In den Katakomben findet er eine bronzene Wegmarke mit dem Namen eines Viertels, das heute unter Haven liegt. In einer späteren Mine kann der Spieler denselben Namen auf einer Lieferliste entdecken. In den Tiefen weisen zwei erhaltene Register unterschiedliche Bewohner aus. Diese Funde geben der Suche nach dem Ursprung einen persönlichen Einsatz. Unter Haven liegen Spuren von Menschen, deren Stadt an der Oberfläche niemand mehr kennt.

| Gebiet | Erkundungsmotiv und Spielidee |
| --- | --- |
| Katakomben | Gedenktafeln und Rückkehrsiegel führen in den ersten Abstieg |
| Minen | Förderlisten, seitliche Schächte und sichtbare Förderwagen kreuzen Taktik und Wegwahl |
| Verfluchter Wald | Unterirdische Wurzeln teilen Sichtlinien und markieren Sammelpunkte |
| Eisige Krypten | Reifspuren kündigen rutschige Bodenabschnitte an |
| Alte Tempel | Klangplatten geben Hinweise auf optionale Rätsel und Schriftstücke |
| Magische Ruinen | Zwei Register derselben Anlage erklären abweichende Wege |
| Kristallhöhlen | Resonanzlinien kündigen kaskadierende Gefahren an |
| Verlorene Tiefen | Abweichende Raumregeln und Bossvarianten verbinden frühere Motive |

Geschichte steckt in Raumdetails, Gegenständen, kurzen Schriftstücken und optionalen Ereignissen. Bestiarium und Fundjournal sammeln entdeckte Einträge. Haupt- und Nebenaufgaben geben Richtungen vor. Rätsel, Geheimräume, Sammelobjekte und Erfolge bleiben freiwillig.

## Expedition und MVP

**v0.1.0 Foundation.** Der Krieger betritt die Siegelkammer unter Haven. Drei goldene Bodenzeichen leuchten bei der ersten Berührung türkis auf. Der Spieler kann sie in beliebiger Reihenfolge besuchen und jederzeit über Esc oder das Menüfeld zurückkehren. Die Zeichen bleiben für die Dauer des Rundgangs aktiv. Der Raum dient dazu, Bewegung, Sicht und Kollisionen auszuprobieren.

In Haven bereitet der Spieler seinen Charakter vor, wählt später Ausrüstung, Fähigkeiten und Zielgebiet und betritt das Portal. Im Dungeon erkundet er Räume, besiegt Gegner, sammelt Funde und entscheidet sich für Abstecher. In regulären Dungeons sichert der Boss den Weg zum Rückkehrsiegel. Wieder in Haven vergleicht der Spieler Beute, investiert in seine Ausrüstung oder Fähigkeiten und wählt den nächsten Abstieg.

**MVP in v0.2.0.** Ein vorgefertigter Krieger startet in einer kleinen Haven-Szene. Das Portal führt in drei feste Katakombenräume mit Schwelle, Kampfkammer und Rückkehrnische. Der Spieler besiegt einen Grabwächter mit Standardhieb und optionalem Schildstoß, erhält 25 XP, nimmt die bronzene Wegmarke auf und aktiviert das geöffnete Siegel. Haven verbucht Fund und XP und speichert. Danach kann der Spieler fortsetzen oder erneut absteigen. Ein weiterer Sieg kann erneut XP geben. Die Wegmarke ist ein einmaliger Fund pro Charakter und erscheint nach erfolgreicher Bergung als leeres Podest. Bei Tod endet die Expedition und der letzte Haven-Stand wird geladen. Laufzeitbeute und XP werden gemeinsam beim Heimweg verbucht. Die Foundation liefert vorher einen separaten Testraum für Bewegung und Eingabe.

## Charakter und Attribute

Der MVP-Krieger startet mit Stärke 5, Geschicklichkeit 3, Intelligenz 2, Vitalität 5, Ausdauer 4 und Willenskraft 3. Später legt die Charaktererstellung Name und Klasse fest. Der Krieger hält Gegner im Nahkampf, der Waldläufer kontrolliert Distanz und Fallen, der Magier steuert Flächen und Elemente, der Nekromant verwaltet Diener und Flüche und der Paladin verbindet Nahkampf mit Schutz und Heilung.

| Attribut | Startformel oder spätere Wirkung |
| --- | --- |
| Stärke | Angriffskraft = Waffengrundwert + 2 × Stärke |
| Geschicklichkeit | Später kritische Chance = 2 % + 0,5 Prozentpunkte je Punkt, maximal 50 %. Angriffstempo +1 % je Punkt, gedeckelt bei +50 % |
| Intelligenz | Später Zauberkraft +2 und maximale Mana-Kapazität +3 pro Punkt |
| Vitalität | Maximales Leben = 60 + 8 × Vitalität. Später +0,05 Leben pro Sekunde je Punkt außerhalb des Kampfes |
| Ausdauer | Klassenressource = 30 + 5 × Ausdauer. Später Grundrüstung +1 und Laufgeschwindigkeit +0,5 % pro Punkt bis maximal +15 % |
| Willenskraft | Klassenregeneration = 3 + 0,5 × Willenskraft pro Sekunde. Später +1 Prozentpunkt Elementarwiderstand je Punkt, gedeckelt bei 60 % |

MVP verwendet Leben, Angriffskraft, Klassenressource und ihre Regeneration. Die Laufgeschwindigkeit bleibt zunächst konstant. Kritische Treffer beginnen später bei 150 % Schaden. Rüstung mindert physischen Schaden, Elementarwiderstände den jeweils zugehörigen Elementarschaden. Für Stufe 2 genügen kumuliert 50 XP, für Stufe 3 insgesamt 125 XP. Vorläufig gilt Schwelle für Stufe n = 25 × (n − 1) × (n + 2) / 2. Der MVP zeigt den Aufstieg und erhöht maximales Leben um 5 je Stufe über 1. Talentwahl und freie Attributpunkte folgen mit Charakterprogression. Die Werte sind Ausgangspunkte fürs Playtesting.

## Echtzeitkampf

Standardhieb trifft in Blickrichtung auf kurze Distanz. Schildstoß kostet 20 Ausdauerpunkte, hat zwei Sekunden Abklingzeit und unterbricht einen vorbereiteten Wächterangriff. Eingabe orientiert sich an der letzten Bewegungsrichtung. Vorläufige Werte sind 18 Waffengrundschaden, 45 Wächter-LP, 15 Schaden beim Wächtertreffer und ein Schildstoß mit halber Angriffskraft. Treffer rechnen einmal pro Angriff. Physischer Schaden wird auf mindestens 1 begrenzt und mit dem Faktor 100 / (100 + Rüstung) reduziert. Cooldown und Ressourcenverbrauch beginnen bei erfolgreicher Aktivierung. Spätere Fähigkeiten können Gegner verlangsamen, Verbündete schützen oder Flächen sperren.

Der Grabwächter nähert sich, zeigt einen 0,6 Sekunden langen Angriffswinkel, schlägt einmal zu und erholt sich kurz. Aus dem Winkel zu laufen vermeidet den Treffer. Schildstoß belohnt Reaktion auf die Ankündigung mit einer Angriffsöffnung. Erst nach dieser Abnahme folgen Ausweichrolle, Projektilgegner, passiver Build-Einfluss, Elementarschaden, Statusregeln und Bossphasen. Der erste Boss soll wiederkehrend Wege sperren, sodass sich sichere Positionen im Kampf verändern.

## Prozedurale Dungeons

Ab v0.3.0 werden geprüfte Raumvorlagen mit typisierten Türen verbunden. Ein Hauptpfad verknüpft Eingang, Kämpfe, Boss und Rückkehr. Optionale Äste können Schätze, Geheimräume, Rätsel, Ressourcen, Händler und Ereignisse tragen. Die technischen Prüfungen stehen in der Architektur. Frühe Generation kombiniert kleine Räume und eine begrenzte Vorlagenauswahl. Zusätzliche Biome, Zwischenbosse und Elitekombinationen wachsen aus geprüften Vorlagen.

Nach der Grundkampagne öffnet **The Endless Descent** den Abstieg ab Tiefe 1. Eine abgeschlossene Tiefe erschließt die nächste. Das Register in Haven zeigt höchsten erfolgreichen Abstieg und aktive Modifikatoren. Modifikatoren verändern Entscheidungsräume, etwa indem angekündigte Resonanzfelder in einzelnen Kammern rasch den sicheren Standplatz wechseln. Tiefere Ebenen kombinieren Gegnerrollen und Bossvarianten mit abgestufter numerischer Skalierung. Exklusive Handwerksmaterialien, einmalige Funde und profilweite Freischaltungen belohnen neue Herausforderungen. Frühere Tiefen bleiben für gezieltes Farming wählbar.

## Loot, Inventar und Handwerk

Im MVP ist die Wegmarke ein garantiertes, einmaliges Fundstück. Später wählen Daten zunächst den zulässigen Drop-Pool für Gebiet, Quelle und Tiefe, danach die Seltenheit und zuletzt passende Zusatzwerte. Boss- und Rezeptquellen dürfen eigene Tabellen besitzen. Prozentwerte unten gelten nur für einen beispielhaften ausrüstungsfähigen Drop im späteren Endgame und sind Testwerte.

| Seltenheit | Farbe | Beispielquote | Funktion |
| --- | --- | ---: | --- |
| Gewöhnlich | Grau | 55 % | Grundwert |
| Ungewöhnlich | Grün | 28 % | Ein Zusatzwert |
| Selten | Blau | 12 % | Zwei Zusatzwerte |
| Episch | Violett | 4 % | Drei Zusatzwerte oder Sockel |
| Legendär | Orange | 0,8 % | Eigener Effekt, etwa größerer Schildstoßwinkel nach Unterbrechung |
| Mythisch | Rot | 0,18 % | Build-Effekt, etwa Ausdauergewinn durch gestoppte Kanalisierung |
| Uralt | Gold | 0,02 % | Eigene Interaktion, etwa kurzes Resonanzfeld beim gelungenen Unterbrechen |

Ausrüstungsplätze umfassen Kopf, Schultern, Brust, Hände, Beine, Füße, Gürtel, Haupthand, Nebenhand, Amulett, zwei Ringe und Relikt. Gegenstandsstufe bestimmt den Grundwertbereich. Verbesserungsstufe, Sockel, Setzugehörigkeit, Elementarschaden und Affixe bleiben separat. Seltenheit erscheint als Text und Symbol. Inventar und Lager bieten Vergleich, Beschreibung, Sortierung, Typ- und Seltenheitsfilter, Stapel, Favoritenschutz sowie Materialübersicht. Charakterübergreifendes Lager folgt der Mehrcharakter-Verwaltung.

Sammelpunkte und Gegner liefern Holz, Stein, Eisen, Silber, Kristalle, Kräuter, Leder, Stoff und magische Materialien. Exklusive Quellen liefern Seelenfragmente, Xixa-Kristalle und Reliktfragmente. Die Schmiede startet mit einem Waffenrezept, einer gezielten Verbesserung und Zerlegung. Alchemie, Schneiderei, Lederverarbeitung, Verzauberung und Juwelenschleifen folgen. Rezepte und Materialquellen sind einsehbar, damit Spieler ihren nächsten Abstieg gezielt wählen. Haven beginnt mit Portal, Fundanzeige und Speicherpunkt. Später ergänzt es Werkstätten, Händler, Lager, Training, Questtafel, Bestiarium und Trophäen.

## Bedienung, Bild und Ton

Das Hauptmenü bietet Abstieg, Steuerung und Beenden mit sichtbarem Fokus. Pfeiltasten und Enter oder ein Mausklick bedienen die Menüs. WASD und Pfeiltasten bewegen den Krieger. Esc führt zurück. Fortsetzen folgt mit den Spielständen. J und K für Angriffe und E für Interaktion sind Vorschläge für den MVP. Die Controller-Belegung folgt in einer späteren Entwicklungsphase.

Im MVP sieht man Leben, Ausdauer, Schildstoßstatus, XP, Fund und Interaktionshinweis. Später folgen belegbare Aktionsleiste, Karte, Minimap, Charakterbogen, Inventar, Skalierung und Schriftgröße. Ziel ist eine gut lesbare Oberfläche bei 1280 × 800 und 1280 × 720. Dunkles Gestein bildet die Kulisse. Bronze markiert benutzbare Infrastruktur, unterschiedliche Konturen und Muster unterscheiden Gefahren, Gegner und Funde. Die Foundation verwendet Pixelgrafik. Das Wappen greift den geborstenen Vermesserring auf.

Haven erhält ruhige Musik, Dungeons reduzierte Texturen aus Klang, Bosse eigene Musik. Warn- und Treffergeräusche unterstützen sichtbare Hinweise. Seltene Funde und Menüs bekommen dezente Signale. Master, Musik, Umgebung, Effekte und UI erhalten getrennte Regler. Für Foundation und MVP ist kein Audiomaterial eingeplant.
