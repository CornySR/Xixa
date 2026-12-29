extends RefCounted

signal changed

enum Slot { BARREL, MAGAZINE, AMMO, CORE, UNIQUE }
const SLOTS := ["Lauf", "Magazin", "Munition", "Energiekern", "Legendärer Effekt"]
const GRADES := ["Gewöhnlich", "Ungewöhnlich", "Selten", "Episch", "Legendär", "Mythisch", "Uralt"]
const COLORS := [Color("c0bfd1"), Color("8bdd87"), Color("68baff"), Color("d693ff"),
		Color("ff9c45"), Color("ff6369"), Color("ffe477")]
const OPTIONS := [
	["rifling", "vent", "scope"],
	["drum", "clip", "finale"],
	["ice", "razor", "hollow"],
	["vampire", "titan", "storm"],
]
# Only one signature weapon fits each gun. Index zero belongs to the axe.
const UNIQUE := ["", "breath", "fork", "needle", "sun"]
# Name, effect description, magnitude at each possible grade.
const MODS := {
	"rifling": ["Schwerer Lauf", "+%d %% Waffenschaden", [8, 12, 16, 20]],
	"vent": ["Kühlrippen", "Schusspause um %d %% kürzer", [8, 12, 16, 20]],
	"scope": ["Fernrohr", "+%d %% Schaden ab 7 m Entfernung", [20, 30, 40, 50]],
	"drum": ["Trommelmagazin", "+%d %% Kapazität, aufgerundet", [20, 35, 50, 75]],
	"clip": ["Schnellverschluss", "Nachladezeit um %d %% kürzer", [10, 15, 20, 25]],
	"finale": ["Schlussakkord", "Letzter Schuss im Magazin macht +%d %% Schaden", [35, 50, 70, 90]],
	"ice": ["Frostsplitter", "Verlangsamt für 2 s um %d %%", [20, 30, 40, 50]],
	"razor": ["Splitterspitzen", "+%d %% kritische Trefferchance", [5, 8, 11, 15]],
	"hollow": ["Hohlspitze", "+%d %% Schaden auf weniger als 4 m", [20, 30, 40, 50]],
	"vampire": ["Blutkern", "Direkte Abschüsse heilen um %d LP", [2, 3, 4, 5]],
	"titan": ["Königsmörder", "+%d %% Schaden gegen Regenten", [25, 40, 55, 75]],
	"storm": ["Sturmkern", "Jeder vierte Treffer springt für %d Schaden über", [22, 32, 42, 52]],
	"breath": ["Der letzte Atemzug", "Abschüsse schleudern bis zu %d Splitter", [3, 4, 5]],
	"fork": ["Donnerchor", "Jeder %d. Treffer führt einen Kettenblitz aus", [3, 2, 1]],
	"needle": ["Seelenspalter", "+%d %% Schaden je durchbohrtem Feind", [45, 70, 95]],
	"sun": ["Zweite Sonne", "Nach 0,35 s folgt eine zweite Explosion mit %d Schaden", [55, 80, 105]],
}
const BASE := {
	"rifling": 0, "vent": 0, "scope": 0, "drum": 0, "clip": 0, "finale": 0,
	"ice": 0, "razor": 0, "hollow": 0, "vampire": 0, "titan": 0, "storm": 0,
	"breath": 0, "fork": 0, "needle": 0, "sun": 0,
}

var grades := {}
var equipped := []
var fresh: Array[String] = []
var builds: Array[Dictionary] = []


func _init() -> void:
	for gun in 5:
		equipped.append(["", "", "", "", ""])
		builds.append(BASE.duplicate())


static func slot_of(id: String) -> int:
	for i in OPTIONS.size():
		if id in OPTIONS[i]:
			return i
	return Slot.UNIQUE if id != "" and id in UNIQUE else -1


static func accepts(id: String, rank: int) -> bool:
	if not MODS.has(id):
		return false
	return rank >= 4 and rank <= 6 if id in UNIQUE else rank >= 0 and rank <= 3


static func magnitude(id: String, rank: int) -> int:
	return MODS[id][2][rank - 4 if id in UNIQUE else rank]


func describe(id: String) -> String:
	var rank: int = grades.get(id, 4 if id in UNIQUE else 0)
	return MODS[id][1] % magnitude(id, rank)


func _refresh(gun: int) -> void:
	# New dictionary per change. Projectiles already in flight keep their original build.
	var build := BASE.duplicate()
	for id in equipped[gun]:
		if id != "":
			build[id] = magnitude(id, grades[id])
	builds[gun] = build


func collect(id: String, rank: int) -> bool:
	if not accepts(id, rank) or rank <= grades.get(id, -1):
		return false
	grades[id] = rank
	fresh.erase(id)
	fresh.append(id)
	for gun in range(1, 5):
		if id in equipped[gun]:
			_refresh(gun)
	changed.emit()
	return true


func install(gun: int, slot: int, id: String) -> bool:
	if gun < 1 or gun > 4 or slot < 0 or slot > Slot.UNIQUE:
		return false
	if id != "":
		if not grades.has(id) or slot_of(id) != slot:
			return false
		if slot == Slot.UNIQUE and UNIQUE[gun] != id:
			return false
	equipped[gun][slot] = id
	fresh.erase(id)
	_refresh(gun)
	changed.emit()
	return true


func restore(data: Variant) -> bool:
	if not data is Dictionary or not data.get("grades") is Dictionary:
		return false
	if not data.get("equipped") is Array or data.equipped.size() != 4:
		return false
	for id in data.grades:
		var value: Variant = data.grades[id]
		if not (value is int or value is float) or value != floor(value) or not collect(id, int(value)):
			return false
	for i in 4:
		var row: Variant = data.equipped[i]
		if not row is Array or row.size() != SLOTS.size():
			return false
		for slot in row.size():
			if not row[slot] is String or not install(i + 1, slot, row[slot]):
				return false
	fresh.clear()
	return true


func snapshot() -> Dictionary:
	return {"grades": grades.duplicate(), "equipped": equipped.slice(1).duplicate(true)}


# Seeded independently of combat, so visuals and critical hits never reroll loot.
static func draw_grade(depth: int, boss: bool, roll: int) -> int:
	var bonus := mini(depth, 30)
	if depth >= 12 and roll < (700 if boss else 40):
		return 6
	if depth >= 6 and roll < (2500 if boss else 160):
		return 5
	if boss or roll < 200 + bonus * 22:
		return 4
	if roll < 900 + bonus * 60:
		return 3
	if roll < 2700 + bonus * 90:
		return 2
	if roll < 6000 + bonus * 90:
		return 1
	return 0


func loot(world_seed: int, depth: int, kills: int, boss: bool) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, depth, kills, boss])
	if not boss and kills % 5 != 3 and rng.randf() >= 0.09:
		return ""
	if boss and not grades.has("breath"):
		collect("breath", 4)
		return "breath"
	var rank := draw_grade(depth, boss, rng.randi_range(0, 9999))
	var candidates: Array[String] = []
	# A regent can promote a complete set to the next tier unlocked at this depth.
	var ceiling := draw_grade(depth, true, 0) if boss else rank
	while rank <= ceiling:
		for id in MODS:
			if accepts(id, rank) and grades.get(id, -1) < rank:
				candidates.append(id)
		if not candidates.is_empty():
			break
		rank += 1
	if candidates.is_empty():
		return ""
	var chosen := candidates[rng.randi_range(0, candidates.size() - 1)]
	collect(chosen, rank)
	return chosen


# Pick an actual improvement up to the grade guaranteed by the key.
func chest(world_seed: int, highest: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, "chest"])
	for rank in range(highest, 1, -1):
		var pool: Array[String] = []
		for id in MODS:
			if accepts(id, rank) and grades.get(id, -1) < rank:
				pool.append(id)
		if not pool.is_empty():
			var id := pool[rng.randi_range(0, pool.size() - 1)]
			collect(id, rank)
			return id
	return ""
