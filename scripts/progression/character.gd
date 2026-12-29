extends RefCounted

signal advanced(level: int)
signal changed

const MAX_LEVEL := 17
const BRANCHES := ["Blutjäger", "Waffenmeister", "Vernichter", "Seelenbinder"]
const TREE := [
	["thirst", "pursuit", "resolve", "feast", "nova", "rage"],
	["focus", "tempo", "aim", "reload", "precision", "glass"],
	["fuse", "range", "sparks", "chain", "powder", "grinder"],
	["chill", "ice", "mark", "lightning", "drain", "harvest"],
]
# Each node needs ONE of the listed parents in its own branch.
const PARENTS := [[], [0], [0], [1], [2], [3, 4]]
const TALENTS := {
	"thirst": ["Lebensraub", "Jeder besiegte Gegner heilt dich um 2 LP."],
	"pursuit": ["Blutspur", "Nach jedem Abschuss läufst du 3 Sekunden lang 20 % schneller."],
	"resolve": ["Notwehr", "Unter 50 % Leben erleidest du 25 % weniger Schaden."],
	"feast": ["Aderlass", "Gegner, die im Umkreis von 4 m sterben, heilen dich um weitere 4 LP."],
	"nova": ["Blutnova", "Stirbt ein Gegner weniger als 4 m entfernt, verursacht seine Blutnova 28 Flächenschaden."],
	"rage": ["Blutrausch", "Unter 30 % Leben verdoppelt sich dein Waffenschaden."],

	"focus": ["Fokus", "Deine Waffen erhalten 10 % kritische Trefferchance. Kritische Treffer verursachen 150 % Schaden."],
	"tempo": ["Feuersturm", "Die Zeit zwischen zwei Schüssen sinkt um 15 %."],
	"aim": ["Ruhige Hand", "Doppelflinte und Nietensturm streuen 35 % weniger."],
	"reload": ["Eilmagazin", "Du lädst alle Schusswaffen in 20 % weniger Zeit nach."],
	"precision": ["Volltreffer", "Kritische Treffer verursachen 200 % statt 150 % Schaden."],
	"glass": ["Glaskanone", "Alle Waffen verursachen 80 % mehr Schaden. Dein maximales Leben halbiert sich."],

	"fuse": ["Zündfunke", "Jeder vierte besiegte Gegner auf einer Ebene explodiert für 36 Schaden in 3 m Umkreis."],
	"range": ["Druckwelle", "Der Radius deiner Explosionen und Blutnovas wächst um 25 %."],
	"sparks": ["Funkenflug", "Deine Waffen erhalten zusätzlich 10 % kritische Trefferchance."],
	"chain": ["Kettenbrand", "Durch Explosionen getötete Gegner lösen eine weitere Explosion mit 36 Schaden aus."],
	"powder": ["Sprengkraft", "Deine Explosionen und Blutnovas verursachen 25 % mehr Schaden."],
	"grinder": ["Fleischwolf", "Du erhältst 5 % kritische Trefferchance. Kritisch getötete Gegner explodieren für 65 Schaden."],

	"chill": ["Frostbiss", "Waffentreffer verlangsamen Gegner 2 Sekunden lang um 25 %."],
	"ice": ["Eisgrab", "Frostbiss verlangsamt Gegner um 50 % statt 25 %."],
	"mark": ["Fluchmal", "Waffentreffer markieren das Ziel für 4 Sekunden. Weitere Waffentreffer verursachen 20 % mehr Schaden."],
	"lightning": ["Seelenblitz", "Jeder vierte Waffentreffer auf der Ebene springt für 35 Blitzschaden auf ein nahes Ziel über."],
	"drain": ["Entzug", "Stirbt ein bereits markierter Gegner, erhältst du 4 LP zurück."],
	"harvest": ["Seelenernte", "Jeder zehnte Gegner kämpft als Geist bis zu 15 Sekunden für dich. Er bleibt auf dieser Ebene."],
}

var xp := 0
var level := 1
var chosen: Array[String] = []
var souls := 0


static func threshold(at: int) -> int:
	return floori(25.0 * (at - 1) * (at + 2) / 2.0)


func points() -> int:
	return level - 1 - chosen.size()


func has(id: String) -> bool:
	return id in chosen


func parents(id: String) -> Array[String]:
	var result: Array[String] = []
	for branch in TREE:
		var index: int = branch.find(id)
		if index >= 0:
			for parent in PARENTS[index]:
				result.append(branch[parent])
			break
	return result


func unlocked(id: String) -> bool:
	if not TALENTS.has(id):
		return false
	var required := parents(id)
	return required.is_empty() or required.any(has)


func learn(id: String) -> bool:
	if points() <= 0 or has(id) or not unlocked(id):
		return false
	chosen.append(id)
	changed.emit()
	return true


func reset() -> void:
	chosen.clear()
	souls = 0
	changed.emit()


func award(amount: int) -> void:
	if amount <= 0 or level >= MAX_LEVEL:
		return
	xp = mini(xp + amount, threshold(MAX_LEVEL))
	while level < MAX_LEVEL and xp >= threshold(level + 1):
		level += 1
		advanced.emit(level)
	changed.emit()


func collect_soul() -> bool:
	if not has("harvest"):
		return false
	souls = (souls + 1) % 10
	changed.emit()
	return souls == 0


func life_limit(base: int) -> int:
	return ceili(base * 0.5) if has("glass") else base


func weapon_factor(health: int, maximum: int, marked: bool) -> float:
	var factor := 1.8 if has("glass") else 1.0
	if has("rage") and health * 10 < maximum * 3:
		factor *= 2.0
	if marked and has("mark"):
		factor *= 1.2
	return factor


func critical_chance() -> float:
	return (int(has("focus")) + int(has("sparks"))) * 0.1 + (0.05 if has("grinder") else 0.0)


func blast_power() -> float:
	return 1.25 if has("powder") else 1.0


func blast_radius() -> float:
	return 1.25 if has("range") else 1.0
