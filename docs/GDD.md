# Game Design Document

**Xixa: The Endless Descent** · v0.2.0-dev.12 · Offline-Retro-Shooter in Ego-Perspektive mit Endlosabstieg

## Aktueller Prototyp

Der Krieger betritt die Katakomben unter Haven. Sobald der letzte Feind einer Ebene fällt, erlöschen die Feuerkugeln und Bodenrunen. Am türkisfarbenen Siegel wählt der Spieler einen von drei Segen. Auf der nächsten Ebene behält er seine bisherige Ausrüstung, erhält bis zu 25 LP zurück und startet mit vollen Magazinen, voller Energie und allen Glutladungen. Die Pause zeigt die Ränge der gewählten Verbesserungen. Ein Speicherpunkt erlaubt die Rückkehr zum jeweiligen Ebenenstart.

In der Siegelgruft führt ein einzelner Durchgang zwischen zwei Gewölben hindurch. Der Frostgang bietet weitere Wege an den Seiten. Die Aschenhallen zwingen zum Umrunden der Mittelwand. Am Blutthron bleibt die Mitte für das Duell mit dem Boss frei. Die 3D-Umgebung verbindet grobe Steintexturen, Pixelwaffen und animierte Gegner mit Fackellicht, Schatten und Nebel. Treffer hinterlassen Blut auf Boden und Wänden. Besiegte Gegner zerfallen in Knochen und Fragmente.

Die sechs großen Dungeons lassen sich im Hauptmenü als erste Ebene wählen. Die Moosgärten führen durch miteinander verbundene Höfe mit Pilzen und Ranken. In der Eisengießerei wechseln kurze Sichtlinien zwischen Öfen mit langen Flankenwegen. Das Sternenarchiv verbindet die Bibliotheksgänge über eine zentrale Kreuzung. In der Siegelgruft warten zum Einstieg 16 Gegner, im Frostgang 18, am ersten Blutthron ein Boss und elf Begleiter. Beim Betreten der großen Dungeons verteilen sich je 48 Feinde auf Zweier- und Dreiergruppen. Gegner reagieren auf Sichtkontakt, Treffer und den Beginn eines Gefechts. Die letzten Gegner machen sich selbst auf den Weg zum Spieler. Eine kleine Karte zeigt die übrigen Gegner, die Blickrichtung und den Ausgang.

Mit dem ersten Schuss auf einer Ebene ändert sich das Verhalten der Gegner. Alle bestehenden Angriffswarnungen, Schadenswerte und Lebenspunkte gelten weiter.

- Skelettwächter, Brecher, Fleischkoloss und Schildwacht sprinten bei freier Sicht innerhalb von zehn Metern einmalig bis zu 0,95 Sekunden mit dem 2,15-fachen Lauftempo.
- Höllenhunde, Blutegel und Schattenläufer nähern sich im Bogen. An Wänden und auf Umwegen folgen sie dem direkten Weg zum nächsten Wegpunkt.
- Kantor, Prismenwächter, Netzspinne und Glockenrufer nutzen die Erholung für einen Seitenschritt. Die Pause bis zum erneuten Ausholen wird um 28 % kürzer. Der Glockenrufer schließt erst alle drei Fächer ab.

| Erste Ebene im klassischen Abstieg | Gegner | Reaktion |
| --- | --- | --- |
| 1 | Skelettwächter | Axthieb unterbrechen oder zurückweichen |
| 1 | Höllenhund | Nach dem Ansetzen seitlich aus der Angriffslinie gehen |
| 1 | Kantor | Beim ersten Fächer seitlich ausweichen. Die zweite Salve lässt die Mitte frei. |
| 1 | Netzspinne | Dem grünen Netz und den vier langsameren Feuerkugeln ausweichen. Ein Treffer verringert das Lauftempo für 1,65 Sekunden um 45 %. |
| 1 | Schattenläufer | Auf die roten Augen schießen. Vor dem Ansturm wird der Körper wieder sichtbar. Seitlich ausweichen. |
| 1 | Blutegel | Beim Sprung seitlich ausweichen. Jeder Treffer heilt den Egel um das Doppelte des zugefügten Schadens bis zu seinem Lebensmaximum. |
| 2 | Brecher | Den Warnkreis verlassen oder im Moment des Schlags springen |
| 2 | Orakel | Das Orakel zuerst töten, bevor es Verbündete heilt |
| 2 | Knochenwirbler | Sechs Salven mit je vier Armen. Nach jeder Angriffsfolge kehrt sich die Drehrichtung um. Ein Axthieb beendet die Folge. |
| 2 | Seuchenträger | Den drei grünen Geschossen und nach seinem Tod dem Gas ausweichen. Nach 0,62 Sekunden trifft der erste Giftimpuls. |
| 3 | Regent | Fächern ausweichen und Bodenschläge überspringen. Ab halbem Leben folgen Angriffe schneller. Auf Ebene 6 kommen Projektilringe hinzu, auf Ebene 9 ein Ansturm. Danach wiederholt sich die Reihenfolge. |
| 4 | Scharfschütze | Beim roten Zielstrahl zur Seite treten. Die Schussrichtung bleibt nach dem Anlegen fest. |
| 4 | Pulverbalg | Abstand halten oder den Gegner vor der Explosion ausschalten |
| 4 | Schlund | Die am eigenen Standort erscheinende Bodenmarkierung verlassen |
| 4 | Irrlicht | Nach seiner Dreiersalve mit einem seitlichen Positionswechsel rechnen |
| 4 | Prismenwächter | Die violetten Geschosse auch nach dem Abprallen beobachten. Sie können zweimal reflektiert werden. |
| 4 | Blutpriester | Das rote Band schützt einen Gegner. Der Priester übernimmt bis zu 45 % des Schadens. Die Verbindung endet bei Sichtverlust, zu großem Abstand oder nach 3,5 Sekunden. |
| 4 | Fleischkoloss | Vor dem Schlag zurückweichen. Beim Tod brechen bis zu zwei Blutegel mit halbem Leben aus dem Körper. |
| 5 | Schildwacht | Beim Ausholen schießen oder mit der Axt die Deckung öffnen. Bis dahin fängt der Schild 75 % ab. Ab halbem Leben zerbricht er dauerhaft. Die Wacht sprintet dann bei freier Bahn durchgehend. |
| 5 | Kettenwächter | Die orange Ziellinie verlassen. Trifft die Kette, zieht sie den Spieler bis zu rund 2,4 Meter heran. |
| 5 | Bombardier | Den Countdown beachten. Nach 0,85 Sekunden trifft die Mitte, nach weiteren 0,34 Sekunden folgen die Flanken. |
| 5 | Höllenkanonier | Zwei versetzte Ringe aus je 14 Projektilen. Die zweite Welle folgt nach 0,45 Sekunden. |
| 5 | Knochenbeschwörer | Aufsteigende Knochen warnen vor einer Wand, die 2,65 Sekunden lang Wege und Geschosse blockiert. Ist der Platz besetzt, folgt ein Fächer. |
| 7 | Nekromant | Kann einmal einen nahen Gefallenen mit halbem Leben wiederbeleben. Möglichst früh ausschalten. |
| 7 | Spiegelmagier | Das Original mit dem goldenen Bruststein treffen. Verbleibende Abbilder feuern beim Angriff je einen zusätzlichen Schuss. |
| 8 | Nachtflügel | Die seitliche Bewegung nach der Siebenersalve beim Zielen einplanen |

Die drei ursprünglichen großen Dungeons enthalten je neun Gegner aus den zwölf Arten von Monster Mayhem. Ab Ebene 7 oder Schlüsselsteinstufe +4 ergänzen die fehlenden Arten die Gruppen. Die Gesamtzahl beim Eintritt bleibt bei 48. Im späteren Endlosabstieg mischen sich in kleineren Räumen jeweils vier neue Arten unter die Gegner. Die drei neuen Bosse bringen beide regionalen Arten als Teil ihrer Eskorte mit.

Bis zu sechs Beschwörungen können gleichzeitig leben. Ein türkisfarbener Ring markiert ihre ersten 0,7 Sekunden, in denen sie noch nicht angreifen. Die Minikarte und der aktuelle Gegnerzähler berücksichtigen sie. Sie zählen für Abschussserien und halten das Portal geschlossen. Für Beute, XP, Bestiarium und den gespeicherten Abschussstand zählt jeder ursprüngliche Gegner einmal.

Ab Ebene 4 erschwert jeweils ein Fluch den Kampf. Hatz beschleunigt die Gegner, Blutmond verkürzt ihre Erholung, Scherben erzeugen beim Tod Projektile und Brandmale markieren den aktuellen Standort für eine verzögerte Explosion. Die Vorschau am Portal erlaubt eine passende Wahl. Das Schutzsiegel unterdrückt den Fluch für die nächste Ebene. Seelenschmaus heilt vollständig. Pulverkammer gewährt zum Start der nächsten Ebene 15 Sekunden Dauerfeuer. Die sieben stapelbaren Segen steigern Axtschaden, Schusswaffenschaden, Heilung bei tödlichen Axthieben, maximales Leben, Nachladegeschwindigkeit, Rüstung oder Lauftempo.

### Character Evolution

Der Charakter erhält für einen regulären Gegner 10 XP, für einen Boss 50 XP und für das Betreten des offenen Portals 25 XP. Der erste Talentpunkt ist nach fünf regulären Gegnern verfügbar. Die Schwelle für Stufe n liegt bei insgesamt 25 × (n − 1) × (n + 2) / 2 XP. Stufe 2 beginnt bei 50 XP, Stufe 3 bei 125 XP und die vorläufige Höchststufe 17 bei 3.800 XP. Jeder Aufstieg gewährt einen frei verteilbaren Punkt. Das maximale Leben steigt durch den Aufstieg allein nicht.

Die 16 Punkte reichen bei 24 Talenten für unterschiedliche Kombinationen. Jeder Pfad beginnt mit einem frei wählbaren Talent und gabelt sich dann. Ein durchgängiger Weg mit vier Punkten genügt bis zum letzten Talent eines Pfads. Mit T pausiert der Kampf. Die Auswahl wirkt beim Schließen sofort. Im Hauptmenü können Spieler ihre Punkte kostenlos neu verteilen.

| Pfad | Spielweise | Letztes Talent |
| --- | --- | --- |
| Blutjäger | Heilung, Bewegung und Risiko bei niedrigem Leben | Blutrausch verdoppelt unter 30 % Leben den Waffenschaden. |
| Waffenmeister | Präzision, Feuerrate und kritische Treffer | Glaskanone bringt 80 % mehr Waffenschaden und halbiert das maximale Leben. |
| Vernichter | Explosionen und Kettenreaktionen | Fleischwolf lässt kritisch getötete Feinde explodieren. |
| Seelenbinder | Verlangsamung, Markierungen und Blitze | Seelenernte lässt jeden zehnten besiegten Gegner als Geist bis zu 15 Sekunden auf der aktuellen Ebene mitkämpfen. |

Eine Niederlage beendet den Abstieg samt Segen. XP, Talente und der Zähler für Seelenernte bleiben beim Charakter. Wer Autospeichern im Talentbaum einschaltet, behält diesen Fortschritt auch über Spielsitzungen hinweg. Ein gespeicherter Ebenenstart verwendet beim Laden den aktuellen Charakter.

### Arsenal

Die erste Runde zeigt früh, wie sich eine Waffe verändern lässt. Nach dem dritten besiegten Gegner einer Ebene und dann bei jedem fünften weiteren gibt es einen Beutewurf. Andere reguläre Gegner haben dafür eine Chance von 9 %. Das Arsenal nimmt jeden neuen oder besseren Bauplan automatisch auf. Wenn die ausgeloste Seltenheitsstufe keinen Fortschritt mehr bietet, entfällt der reguläre Fund. Die Anzeige nennt Waffe oder Mod und Seltenheit. Ab Selten erklingt zusätzlich das Siegelgeräusch.

Mit I pausiert der Kampf. Die Auswahl verändert nur die oben gewählte Schusswaffe. Der Vergleich zeigt Schaden eines vollen Treffers, Kapazität, Schusspause, Nachladezeit oder Zeit pro Ladung und kritische Trefferchance ohne Talente, Segen und situationsabhängige Boni. Ein Bauplan ist auf beliebig vielen passenden Waffen einsetzbar. Bei einem neuen Rang wirkt die Verbesserung auf allen bereits ausgerüsteten Waffen. Die folgenden zwölf Mods reichen von Gewöhnlich bis Episch.

| Platz | Wahlmöglichkeiten |
| --- | --- |
| Lauf | Schwerer Lauf für Schaden, Kühlrippen für Feuerrate oder Fernrohr für mehr Schaden ab sieben Metern |
| Magazin | Trommelmagazin für Kapazität, Schnellverschluss für Nachladezeit oder Schlussakkord für den letzten Schuss |
| Munition | Frostsplitter für Verlangsamung, Splitterspitzen für kritische Treffer oder Hohlspitze für kurze Distanz |
| Energiekern | Blutkern für Heilung bei direkten Abschüssen, Königsmörder für Bosse oder Sturmkern für Blitzschaden bei jedem vierten Treffer |

Der fünfte Platz ist für einen besonderen Bauplan der jeweiligen Waffe reserviert. Der erste Boss belohnt den Spieler mit „Der letzte Atemzug“, falls der Bauplan noch fehlt. Der Schaden der Doppelflinte steigt um 35 %, die Schrotzahl von 12 auf 14, die Nachladezeit sinkt um 20 %. Bis zu drei Splitter treffen bei einem direkten Abschuss weitere Gegner. Donnerchor lässt Blitze vom Nietensturm überspringen, Seelenspalter verstärkt den Strahl der Seelenlanze pro durchbohrtem Gegner und Zweite Sonne erzeugt einen Nachschlag des Glutwerfers.

Die vier besonderen Baupläne beginnen als legendäre Funde. Ab Ebene 6 kommen mythische, ab Ebene 12 uralte Varianten hinzu. Sie erhöhen die Splitterzahl, Blitzfrequenz, Durchschlagswirkung oder den Schaden der zweiten Explosion. Regenten wählen eine höhere freigeschaltete Stufe, wenn die gewürfelte Stufe bereits vollständig gesammelt ist. Die Sammlung umfasst vorerst 16 Baupläne. Ist sie vollständig ausgebaut, kommen keine weiteren Verbesserungen hinzu.

### Living Dungeons

Jede große Ebene im Endlosabstieg hat zusätzlich zu den 48 ersten Gegnern eine Reserve von 32 Feinden. Pro weiterer Ebene kommen vier hinzu, bis die Reserve 64 umfasst. Diese Gegner geben regulär Erfahrung und Beute. Die Anzeige zählt sie von Beginn an mit. Beschwörungen und optionale Ereignisgegner kommen erst bei der Ankunft zum Zähler hinzu.

Nach drei regulären Abschüssen kann der erste Trupp erscheinen. Eine schnelle Serie verkürzt den Abstand zwischen den Gruppen. Sind kaum noch Gegner aktiv, darf nach vier ruhigen Sekunden ein Trupp früher kommen. Bei erlittenem Schaden pausiert das Nachrücken für 1,65 Sekunden, bei höchstens 35 % Leben für 3,8 Sekunden. Jede dritte Gruppe bringt drei Sekunden Ruhe vor neuem Nachschub. Bereits aktive Feinde und angekündigte Ankünfte bleiben gefährlich.

Nach sechs regulären Abschüssen erscheint der optionale Altar. E startet das angezeigte Ereignis bei freier Sicht innerhalb von 2,8 Metern. Währenddessen pausiert der reguläre Nachschub. Die Herausforderung und alle noch lebenden Gegner müssen vor dem Ebenenwechsel erledigt sein. Der Tod oder die Flucht des Goblins beendet seine Jagd.

| Ereignis | Ablauf |
| --- | --- |
| Blutmondhorde | Vier Trupps zu je vier Gegnern greifen in kurzen Abständen an. Die nächste Gruppe darf beginnen, während noch bis zu vier Vorgänger leben. |
| Verfluchte Truhe | 45 Sekunden überleben. Bis zu neun Gruppen aus Wächter, Höllenhund und Kantor rücken nach. Die Uhr stoppt in der Pause. |
| Dämoneninvasion | Drei zerstörbare Portale können je viermal Höllenhunde rufen. Der gemeinsame Grenzwert von sechs lebenden Beschwörungen gilt weiterhin. |
| Schatzgoblin | Der Goblin sucht einen Fluchtweg durch die Räume. 18 Sekunden nach seiner Ankunft entkommt er ohne Belohnung. |
| Blutarena | Drei Wellen mit drei, vier und vier Gegnern. Vor jeder neuen Welle müssen alle Vorgänger fallen und die Figur höchstens zwölf Meter vom Altar entfernt sein. |
| Geheimportal | Teleport in einen entfernten Flügel derselben Ebene. Der Rissfürst wechselt zwischen einem gezielten Fächer und einem abprallenden Ring. Unter halbem Leben verdichtet er die Muster und markiert zusätzliche Bodentreffer. |

Bei Erfolg erhält der Spieler einmalig 25 Taler, acht Sekunden Dauerfeuer und, sofern verfügbar, eine Verbesserung aus der Bauplantruhe bis Selten, ab Ebene 4 bis Episch. Ereignisgegner verlängern Abschussserien. Die Einzelbeute und die Statistik abgeschlossener Ebenen bleiben den regulären Gegnern vorbehalten. Die bisherigen Schlüsselsteinläufe behalten ihre feste Länge und Zeitmessung.

### Blood & Chaos

Die neuen großen Gebiete kombinieren 19 Gruppen mit drei Heiltränken und drei Kisten für Dauerfeuer. Unter den ersten 48 Feinden sind je drei Vertreter der beiden örtlichen Arten. Je einer steht im nächsten Trupp am Eingang. Beim Direkteinstieg durchläuft der Spieler zuerst das gewählte Gebiet und die beiden anderen Dungeons seiner Gruppe. Auf den Ebenen 5, 7 und 8 folgt die zweite Gruppe. Wer in einem der drei neuen Dungeons beginnt, trifft auf Ebene 3 auf dessen Boss. Auf Ebene 6 und 9 folgen die zwei anderen neuen Bosse, anschließend die drei Regenten.

| Gebiet | Erster klassischer Besuch | Wege und Gegner |
| --- | --- | --- |
| Blutkathedrale | Ebene 10 | Ein hohes Mittelschiff mit Schusslinien über mehrere Gruppen. Die Seitenkapellen bieten Deckung. Die drei Fächer des Glockenrufers wandern seitwärts. Die Sichelflügel verschießen vier abprallende Kugeln über Kreuz und gleiten zur Seite. |
| Seuchensumpf | Ebene 11 | Umwege zwischen Wurzelinseln und kurze Durchstiche nahe dem Portal. Die Giftkröte markiert die frühere Position des Spielers. Nach 0,94 Sekunden entsteht dort Gas. Die Sumpfmücke zielt bei Bewegung voraus und weicht auf kurze Distanz zurück. |
| Knochenfestung | Ebene 13 | Flankengänge um eine innere Festung mit engen Durchlässen. Die Beinballiste feuert drei Schusspaare mit einer freien Bahn in der Mitte. Der Sturmbock stürmt geradeaus und stößt den Spieler bei einem Treffer zurück. |

Im klassischen Abstieg bleiben die ersten drei Bosskämpfe erhalten. Auf den Ebenen 12, 15 und 18 folgen Blutseraph, Sumpfmutter und Knochenmarschall. Der Seraph feuert sich kreuzende Fächer aus beiden Flügeln. Die Sumpfmutter kombiniert schnelle Netze mit einem langsamen Geschossring. Der Marschall wechselt zwischen abprallenden Fächern und Ansturm. Die drei neuen Bosse lösen ihre folgenden Spezialangriffe sowohl im Endlosabstieg als auch mit einem Schlüsselstein aus.

### Into the Abyss

Die sechs großen Dungeons haben je einen eigenen Schlüssel von +1 bis +20. Der Spieler entscheidet vor dem Start über Stufe und Zeitbonus. In der Vorschau sieht er alle aktiven Modifikatoren. Der erste Raum enthält 48 Gegner, der zweite elf Begleiter und den jeweiligen Boss. Dazwischen gibt es einen Segen und die übliche Versorgung. Ein Sieg setzt voraus, dass alle Feinde tot sind und der Krieger das zweite Portal erreicht. Beim Tod bleibt die Stufe erhalten.

Jede Stufe über +1 erhöht die Lebenspunkte der Gegner um 8 % des Grundwerts und den eingehenden Schaden um 4 % des Grundwerts. Eliten haben zusätzlich 45 % und Bosse 35 % mehr Leben. Ab +1, +4, +8 und +12 wirkt jeweils ein weiterer Modifikator. Hatz beschleunigt Bewegungen, Blutmond verkürzt Angriffspausen, Scherben erzeugen Geschosse beim Tod und Brandmale erscheinen unter dem Spieler. Spiegelglas lässt normale Kugeln einmal abprallen, Dürre reduziert Tränke auf 18 LP, Nachhall erzeugt bei jeder dritten Tötung eine Bodenrune und Orkan beschleunigt Geschosse um 25 %.

Anfangs tragen zwei Feinde im Dungeon und einer in der Arena eine Krone. Auf +5 und +10 kommt in jedem Raum eine weitere Elite hinzu. Kronenwächter reduzieren den ersten Treffer um 70 %. Sturmrufer kündigen eine zusätzliche Salve aus fünf Geschossen an. Blutfresser heilen beim Tod anderer Gegner in Sichtweite innerhalb von sechs Metern bis zu 20 % ihres Lebens.

| Dungeon | Zeit für zwei Stufen | Angriff des Bosses bei ⅔ und ⅓ Leben | Siegel je Rang |
| --- | --- | --- | --- |
| Moosgärten | 03:00 | Drei Dornenkreise um die aktuelle Position des Spielers | +5 LP |
| Eisengießerei | 03:15 | Wachsender Feuerring, bei der zweiten Welle schneller | 4 % kürzere Nachladezeit |
| Sternenarchiv | 03:30 | Abprallender Fächer aus neun und später dreizehn Geschossen | +2 Prozentpunkte kritische Trefferchance |
| Blutkathedrale | 03:30 | Blutorgel mit zwei, dann drei Reihen zu je 18 Geschossen. Die goldenen Linien markieren den freien Mittelgang. | +5 LP |
| Seuchensumpf | 03:45 | Faulbrut mit drei, dann vier Giftblasen, die im Abstand von 0,76 Sekunden auf die jeweilige Position des Spielers zielen | 4 % kürzere Nachladezeit |
| Knochenfestung | 04:00 | Vier Schädel nehmen den Spieler zweimal ins Kreuzfeuer. Blau und Orange markieren die Zielrichtungen der beiden Salven mit je drei, später fünf Geschossen pro Schädel. | +2 Prozentpunkte kritische Trefferchance |

Ohne Uhr oder über der Zielzeit zählt der Sieg für eine Stufe. Bei höchstens 75 % der Zielzeit zählt er für drei Stufen. Die Freischaltung wird von der gespielten Stufe aus berechnet und kann nie sinken. Für Siege ab +1, +5, +10, +15 und +20 steigt jeweils ein Siegelrang bis zum Maximum von fünf. Je Effekt gilt der höhere Rang des zugehörigen Routenpaars gemeinsam für alle Schlüsselsteinläufe. Die Obergrenzen bleiben bei 25 LP, 20 % kürzerer Nachladezeit und 10 Prozentpunkten kritischer Trefferchance.

Ein Abschluss gibt 50 XP plus 10 XP pro Schlüsselstufe bis zum Charakterlimit. Die Truhe vergibt die beste noch mögliche Verbesserung bis zur freigeschalteten Seltenheit. Auf +1 ist das Selten, auf +4 Episch, auf +6 Legendär, auf +10 Mythisch und auf +15 Uralt. Gegnerbeute bleibt davon unabhängig. Die Truhe weist auf eine ausgeschöpfte Sammlung hin, wenn alle dort verfügbaren Baupläne bereits vorhanden sind.

### Xixa Haven

Die Halle ist über das Hauptmenü und zwischen Kämpfen erreichbar. In den Seitenschiffen liegen sechs Werkstätten und Verkaufsstände. Auf der Südseite stehen die sechs Auszeichnungen. Gegenüber öffnet das Portal den nächsten Abstieg. Die Figur geht mit WASD und interagiert mit E. Der Wegweiser über Tab oder Esc ermöglicht den direkten Zugriff auf dieselben Stationen. Über I und T bleiben Arsenal und Talentbaum erreichbar.

Die erste Siegelgruft liefert 16 Taler, fünf Eisen und vier Kräuter. Damit lässt sich eine fehlende normale Mod schmieden und ein Heiltrank brauen. Ein Boss gibt zehn Taler, alle anderen Gegner einen. Der dritte, sechste und jeder weitere dritte Abschuss einer Ebene liefert je ein Eisen. Jeder vierte liefert ein Kraut. Der Händler verkauft Eisen für vier und Kräuter für drei Taler. Er kauft Eisen für zwei und Kräuter für einen Taler zurück.

An der Schmiede kostet die Herstellung vier Taler und zwei Eisen. Der Aufstieg auf Ungewöhnlich, Selten und Episch kostet das Zwei-, Drei- und Vierfache. Eine bereits montierte Mod übernimmt den neuen Rang. Die Waffenkammer öffnet das Arsenal, in dem alle Waffen neu bestückt werden können. Legendäre und höhere Baupläne bleiben besondere Funde.

Das Labor braut Blutklee aus zwei, Steinhaut und Feueratem aus je drei Kräutern. Blutklee stellt bis zu 45 LP wieder her. Steinhaut verhindert zwölf Sekunden lang sechs Schadenspunkte pro Treffer bis auf einen Mindestschaden von eins. Feueratem reduziert zwölf Sekunden lang die Schusspausen um 25 %. Die Truhe fasst neun Tränke je Sorte. Am Gürtel liegt eine Sorte bereit. Q verbraucht höchstens einen Trank je Raum. Bei vollen LP bleibt Blutklee erhalten.

Das Bestiarium zeigt nach der ersten Tötung jeder Art Bild, Grundwerte, Abschusszahl und einen Kampftipp. Die Auszeichnung Sohlenschreiber bleibt bei 14 entdeckten Arten erhalten, Meisterjäger erfordert 26 der 35 Arten. Dreifache Krone erfordert je einen Sieg über Blutseraph, Sumpfmutter und Knochenmarschall. Die übrigen Trophäen belohnen die Rückkehr mit der bronzenen Wegmarke, den ersten besiegten Regenten, Ebene 10 und je einen Sieg in den drei ursprünglichen Schlüsselsteindungeons.

Die folgenden Abschnitte beschreiben das längerfristige Zielbild.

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

**Erste Rückkehr in v0.2.0-dev.8.** Am offenen Portal der Siegelgruft nimmt der Krieger die bronzene Wegmarke mit. Er kann direkt nach Haven zurückkehren oder zunächst tiefer absteigen. Der nächste Besuch in Haven stellt den Fund einmalig aus. Seine Inschrift verrät den Namen Kupfersteg. XP und Vorräte bleiben auch nach einer Niederlage erhalten.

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

Das spätere Attributsystem soll Leben, Angriffskraft, Klassenressource und ihre Regeneration steuern. Die aktuellen Talente ermöglichen kritische Treffer mit 150 % Schaden und bis zu 200 % mit Volltreffer. Rüstung soll physischen Schaden mindern, Elementarwiderstände den jeweils zugehörigen Elementarschaden. Die Formeln für Attribute sind Entwurfswerte.

## Echtzeitkampf

Eine Serie bleibt bei höchstens 2,5 Sekunden Abstand zwischen Abschüssen erhalten. Jeder vierte Abschuss verlängert das Dauerfeuer um vier Sekunden, Munitionspäckchen um acht. Zu Beginn und bei jeder Verlängerung füllen sich die Magazine von Doppelflinte und Nietensturm. Während der Wirkung laden beide sofort nach. Der Nietensturm behält seine Hitze. Die Lanze und der Werfer regenerieren in dieser Zeit 25 % schneller. Das ergibt ohne weitere Boni 1,6 Sekunden pro Strahl und vier Sekunden pro Glutladung. Die Zeit läuft nur im Kampf und verfällt beim Verlassen der Ebene.

Bei einem einzelnen Klick gilt ein Eingabefenster von fünf Physikschritten. Der nächste erlaubte Schuss verbraucht den Klick. Ein Waffenwechsel oder der Beginn des Nachladens verwirft ihn. Die Waffe bewegt sich beim Schuss unabhängig vom Blick. Tödliche Treffer lassen die diagonalen Striche des Fadenkreuzes für 0,17 Sekunden nach außen wandern.

| Schusswaffe | Kapazität | Schusspause | Nachladen oder Aufladen |
| --- | ---: | ---: | ---: |
| Doppelflinte | 2 | 0,35 s | 0,70 s je Magazin |
| Nietensturm | 36 | 0,075–0,18 s | 0,82 s je Magazin |
| Seelenlanze | 100 Energie | 0,60 s | 25 Energie in 2 s |
| Glutwerfer | 3 Ladungen | 0,55 s | 5 s je Ladung |

Der Krieger beginnt mit 100 LP und zwei geladenen Patronen. Doppelflinte und Nietensturm haben unbegrenzte Reserven. Ein Schuss der Flinte verschickt zwölf Trefferstrahlen mit je zehn Schaden. Nach dem zweiten Schuss lädt die Flinte automatisch nach. Ein Waffenwechsel bricht das Nachladen ab. Die Axt trifft nach 0,19 Sekunden alle sichtbaren Gegner im Schlagbogen bis 2,55 Meter Entfernung für je 44 Schaden. Ein Schwung dauert 0,55 Sekunden.

Die Axt bleibt die einzige Nahkampfwaffe. Der Nietensturm verursacht 17 Grundschaden pro Niete. Jeder Schuss erzeugt 1/24 des maximalen Hitzewerts. Oberhalb von 50 % steigen die Streuung und die Zeit zwischen Schüssen linear an. Bei voller Hitze bleibt die Waffe einsatzbereit. Die Abkühlung setzt 0,25 Sekunden nach dem letzten Schuss ein und baut pro Sekunde 55 Prozentpunkte ab.

Die Seelenlanze kostet 25 Energie pro Schuss und trifft hintereinander stehende Gegner für je 112 Grundschaden. Der Glutwerfer gewinnt für jeden direkten Abschuss mit einer anderen Waffe eine Sekunde Ladezeit. Explosionen, Blitze, Splitter und Geister lösen diesen Bonus nicht aus. Abkühlung und Regeneration laufen auch nach einem Wechsel weiter. Boni für Magazin und Nachladen gelten bei beiden selbstladenden Waffen für die maximale Zahl an Schüssen und die Zeit pro Ladung.

Der Glutwerfer verschießt mit 21 m/s fliegende Geschosse. Beim Aufschlag entsteht ein Wirkungsradius von 4,4 Metern. Der Schaden sinkt vom Zentrum um 26 pro Meter. Wände schützen vor dem Strahl und der Explosion. Der Spieler erleidet durch eigene Explosionen keinen Schaden. Eisenhagel erhöht den Grundschaden aller Schusswaffen um 20 % pro Rang.

Ein Skelettwächter beginnt auf Ebene 1 mit 72 LP und holt 0,58 Sekunden lang aus. Zurückweichen oder ein rechtzeitiger Axthieb verhindert den Treffer mit 16 Schaden. Normale und reflektierte Feuerkugeln verursachen acht Grundschaden, grüne Netze sechs. Heiltränke stellen bis zu 35 LP wieder her. Gegner erhalten pro weiterer Ebene 3,5 % ihrer Basis-LP dazu, bis sie den doppelten Ausgangswert erreichen. Alle Zahlen sind vorläufig.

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
| Legendär | Orange | 0,8 % | Eigener Waffeneffekt wie Splitter bei Abschüssen |
| Mythisch | Rot | 0,18 % | Build-Effekt, etwa Ausdauergewinn durch gestoppte Kanalisierung |
| Uralt | Gold | 0,02 % | Eigene Interaktion, etwa kurzes Resonanzfeld beim gelungenen Unterbrechen |

Ausrüstungsplätze umfassen Kopf, Schultern, Brust, Hände, Beine, Füße, Gürtel, Haupthand, Nebenhand, Amulett, zwei Ringe und Relikt. Gegenstandsstufe bestimmt den Grundwertbereich. Verbesserungsstufe, Sockel, Setzugehörigkeit, Elementarschaden und Affixe bleiben separat. Seltenheit erscheint als Text und Symbol. Inventar und Lager bieten Vergleich, Beschreibung, Sortierung, Typ- und Seltenheitsfilter, Stapel, Favoritenschutz sowie Materialübersicht. Charakterübergreifendes Lager folgt der Mehrcharakter-Verwaltung.

Sammelpunkte und Gegner liefern Holz, Stein, Eisen, Silber, Kristalle, Kräuter, Leder, Stoff und magische Materialien. Exklusive Quellen liefern Seelenfragmente, Xixa-Kristalle und Reliktfragmente. Die Schmiede startet mit einem Waffenrezept, einer gezielten Verbesserung und Zerlegung. Alchemie, Schneiderei, Lederverarbeitung, Verzauberung und Juwelenschleifen folgen. Rezepte und Materialquellen sind einsehbar, damit Spieler ihren nächsten Abstieg gezielt wählen. Haven beginnt mit Portal, Fundanzeige und Speicherpunkt. Später ergänzt es Werkstätten, Händler, Lager, Training, Questtafel, Bestiarium und Trophäen.

## Bedienung, Bild und Ton

Das Hauptmenü bietet Abstieg, Steuerung und Beenden mit sichtbarem Fokus. Pfeiltasten und Enter oder ein Mausklick bedienen die Menüs. WASD und Pfeiltasten bewegen den Krieger. Die Maus steuert die Blickrichtung. Linksklick greift an, 1 und 2 oder das Mausrad wechseln die Waffe. Esc öffnet die Pause. Fortsetzen aus dem Hauptmenü folgt mit den Spielständen. Die Controller-Belegung folgt in einer späteren Entwicklungsphase.

Der 3D-Prototyp zeigt Leben, Magazinstand, Hitze, Ladungen, besiegte Gegner, Stufe, XP, freie Talentpunkte und neue Baupläne. Für den MVP kommt ein Interaktionshinweis hinzu. Später folgen belegbare Aktionsleiste, Karte, Minimap, Charakterbogen, Inventar, Skalierung und Schriftgröße. Ziel ist eine gut lesbare Oberfläche bei 1280 × 800 und 1280 × 720. Dunkles Gestein bildet die Kulisse. Bronze markiert benutzbare Infrastruktur, unterschiedliche Konturen und Muster unterscheiden Gefahren, Gegner und Funde. Die Foundation verwendet Pixelgrafik. Das Wappen greift den geborstenen Vermesserring auf.

Haven erhält ruhige Musik, Dungeons reduzierte Texturen aus Klang, Bosse eigene Musik. Warn- und Treffergeräusche unterstützen sichtbare Hinweise. Seltene Funde und Menüs bekommen dezente Signale. Master, Musik, Umgebung, Effekte und UI erhalten getrennte Regler. Im 3D-Prototyp begleiten sechs synthetische Klänge die Kämpfe und das Einsammeln der Vorräte.
