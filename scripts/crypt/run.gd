extends RefCounted

# Snapshot at the entrance. Only taking a blessing advances the run.
const Bosses := preload("res://scripts/crypt/bosses.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const Keystones := preload("res://scripts/progression/keystones.gd")

enum Layout { CRYPT, CLOISTER, ARENA, FORK, GARDEN, FOUNDRY, VAULT, CATHEDRAL, MARSH, FORTRESS }
enum Curse { NONE, HASTE, SHARDS, SIGILS, FRENZY, MIRROR, FAMINE, ECHO, STORM }

const AREAS := ["Siegelgruft", "Frostgang", "Blutthron", "Aschenhallen",
	"Moosgärten", "Eisengießerei", "Sternenarchiv", "Blutkathedrale", "Seuchensumpf", "Knochenfestung"]
const LARGE := [Layout.GARDEN, Layout.FOUNDRY, Layout.VAULT, Layout.CATHEDRAL, Layout.MARSH, Layout.FORTRESS]
const LARGE_COUNT := 48
const MAX_RESERVE := 64
const OPENING := ["guard", "guard", "guard", "hound", "guard", "weaver", "cantor", "guard",
		"guard", "cantor", "hound", "shade", "leech", "guard", "cantor", "hound"]
const ESCORT := ["guard", "hound", "guard", "cantor", "hound", "guard"]
const WINGS := [
	["weaver", "wisp", "hound"],
	["bomber", "guard", "cantor"],
	["prism", "wisp", "cantor"],
	["cantor", "hound", "harpy"],
	["weaver", "wisp", "hound"],
	["guard", "bastion", "bomber"],
]
const TROOPS := ["weaver", "hunter", "bomber", "maw", "wisp", "prism"]
const MONSTERS := ["necromancer", "priest", "mason", "shade", "colossus", "leech",
		"plague", "jailer", "mortar", "gunner", "spinner", "illusionist"]
const LOCALS := [["bell", "sickle"], ["toad", "mosquito"], ["ballista", "ram"]]
const SPECIALISTS := [
	["plague", "plague", "leech", "leech", "shade", "shade", "priest", "colossus", "spinner"],
	["jailer", "mortar", "gunner", "mason", "colossus", "spinner", "jailer", "gunner", "leech"],
	["necromancer", "illusionist", "priest", "mason", "shade", "spinner", "illusionist", "shade", "spinner"],
	["bell", "sickle", "bell", "sickle", "bell", "sickle", "priest", "shade", "leech"],
	["toad", "mosquito", "toad", "mosquito", "toad", "mosquito", "plague", "leech", "colossus"],
	["ballista", "ram", "ballista", "ram", "ballista", "ram", "mason", "spinner", "jailer"],
]
const CURSES := ["", "Hatz", "Scherben", "Brandmale", "Blutmond",
	"Spiegelglas", "Dürre", "Nachhall", "Orkan"]
const EFFECTS := [
	"", "Gegner bewegen sich 25 % schneller", "Besiegte Gegner schleudern Feuerkugeln",
	"Feuerrunen entstehen unter deinen Füßen", "Gegner greifen schneller wieder an",
	"Normale Feuerkugeln prallen einmal ab", "Tränke heilen nur 18 LP",
	"Jeder dritte Tod hinterlässt eine Bodenrune", "Gegnerische Geschosse fliegen 25 % schneller",
]
const BOSSES := ["Der Blutregent", "Der Dornenregent", "Der Ascheregent",
	"Der Blutseraph", "Die Sumpfmutter", "Der Knochenmarschall"]
const KEEPERS := [1, 2, 0, 3, 4, 5]
const PHASES := ["Dornenfallen", "Glutwelle", "Spiegelsturm", "Blutorgel", "Faulbrut", "Kreuzfeuer"]
const PHASE_HINTS := ["Verlasse die drei Dornenkreise", "Überspringe den wachsenden Feuerring",
	"Weiche dem abprallenden Fächer aus", "Bleib zwischen den goldenen Linien",
	"Lauf weiter, die Giftblasen folgen dir", "Verlasse das Fadenkreuz bei jedem Farbwechsel"]
const BLESSINGS := {
	"edge": ["Knochenspalter", "+14 Schaden pro Axthieb", 5],
	"shot": ["Eisenhagel", "+20 % Grundschaden für alle Schusswaffen", 5],
	"leech": ["Blutdurst", "+3 Leben pro Todesstoß mit der Axt", 3],
	"heart": ["Riesenherz", "+25 maximales Leben", 4],
	"loader": ["Schnelllader", "0,12 s schneller nachladen", 4],
	"armor": ["Eisenhaut", "2 Schaden weniger pro Treffer", 3],
	"stride": ["Windschritt", "+10 % Lauftempo", 3],
	"feast": ["Seelenschmaus", "Leben vollständig auffüllen", 0],
	"cache": ["Pulverkammer", "Nächste Ebene mit %d s Dauerfeuer starten" % Arsenal.CACHE_SECONDS, 0],
	"ward": ["Schutzsiegel", "Nächste Ebene ohne Fluch", 0],
}

var entry := Layout.CRYPT
var world_seed := randi()
var depth := 1
var legacy_floor := false
var slain := 0
var life := 100
var cache := false
var slot := 1
var ranks := {}
var ward := false

# A key is a two-room challenge. The ordinary endless run uses level zero.
var key_level := 0
var route := -1
var timed := false
var elapsed := 0.0
var modifiers: Array[int] = []
var seals := [0, 0, 0]


func start_key(index: int, level: int, clock_on: bool, progress: Keystones) -> bool:
	if index < 0 or index >= LARGE.size() or level < 1 or level > progress.available(index):
		return false
	route = index
	entry = LARGE[index]
	key_level = level
	timed = clock_on
	modifiers = roll_modifiers(world_seed, route, key_level)
	for i in 3:
		seals[i] = progress.bonus_rank(i)
	life = max_life()
	return true


static func roll_modifiers(key_seed: int, index: int, level: int) -> Array[int]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([key_seed, index, level, "affixes"])
	var pool := range(1, CURSES.size())
	var result: Array[int] = []
	for i in 1 + int(level >= 4) + int(level >= 8) + int(level >= 12):
		result.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return result


func has_effect(id: Curse) -> bool:
	return id in modifiers if key_level else curse(depth) == id


func time_ms() -> int:
	return clampi(roundi(elapsed * 1000.0), 1, Keystones.MAX_MS) if timed else 0


func elite_slots(foes: Array) -> Dictionary:
	var result := {}
	if key_level == 0:
		return result
	var rng := _random(depth + 2000)
	var eligible := []
	for i in foes.size():
		if foes[i] not in Bosses.IDS and foes[i] != "bomber":
			eligible.append(i)
	var amount := (2 if depth == 1 else 1) + int(key_level >= 5) + int(key_level >= 10)
	var first := rng.randi_range(0, 2)
	for i in mini(amount, eligible.size()):
		var index: int = eligible.pop_at(rng.randi_range(0, eligible.size() - 1))
		result[index] = 1 + (first + i) % 3
	return result


func layout(at: int) -> Layout:
	if key_level:
		return entry if at == 1 else Layout.ARENA
	if at % 3 == 0:
		return Layout.ARENA
	# Old checkpoints replay the original entrance, then join the extended cycle.
	if legacy_floor and at == depth:
		if entry != Layout.CRYPT and at < 5:
			return LARGE[(entry - Layout.GARDEN + mini(at - 1, 2)) % 3]
		if at >= 8:
			var old := [Layout.CRYPT, Layout.GARDEN, Layout.CLOISTER, Layout.FOUNDRY, Layout.FORK, Layout.VAULT]
			return old[(world_seed + at - floori(at / 3.0)) % old.size()]
		if at == 5 and entry != Layout.CRYPT:
			return Layout.FORK
	elif entry != Layout.CRYPT and at <= 8:
		# Two trios, starting with the selected region and its neighbours.
		var first := entry - Layout.GARDEN
		var offset := at - 1 - floori(at / 3.0)
		var group := 3 if (first >= 3) == (offset < 3) else 0
		return LARGE[group + (first + offset) % 3]
	match at:
		1: return Layout.CRYPT
		2: return Layout.CLOISTER
		4: return Layout.GARDEN
		5: return Layout.FOUNDRY
		7: return Layout.VAULT
		8: return Layout.FORK
		10: return Layout.CATHEDRAL
		11: return Layout.MARSH
		13: return Layout.FORTRESS
	var rooms := [Layout.CRYPT, Layout.CLOISTER, Layout.FORK] + LARGE
	var index := at - floori(at / 3.0)
	return rooms[(world_seed + index) % rooms.size()]


func boss_type() -> int:
	if key_level:
		return KEEPERS[route]
	var index := floori((depth - 1) / 3.0)
	if legacy_floor:
		return index % 3
	if entry >= Layout.CATHEDRAL:
		if index % 6 < 3:
			return 3 + (entry - Layout.CATHEDRAL + index) % 3
		return index % 3
	return index % BOSSES.size()


func curse(at: int) -> Curse:
	if at <= 3 or (ward and at == depth):
		return Curse.NONE
	var rng := _random(at - (at - 4) % 4)
	return (1 + (rng.randi() + at) % 4) as Curse


func _random(at: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + at * 7919
	return rng


func reserve() -> int:
	if key_level or legacy_floor or layout(depth) not in LARGE:
		return 0
	return mini(MAX_RESERVE, 32 + 4 * (depth - 1))


func lineup() -> Array:
	var room := layout(depth)
	if depth == 1 and room == Layout.CRYPT:
		return OPENING.duplicate()
	var boss := room == Layout.ARENA
	var foes := ["guard", "hound", "cantor", "crusher", "hound", "guard", "oracle"]
	var pool := ["hound", "guard", "cantor", "crusher", "guard", "hound"]
	if depth >= 5 or key_level >= 3:
		foes[5] = "bastion"
		pool.append("bastion")
	if depth >= 8 or key_level >= 6:
		foes[4] = "harpy"
		pool.append("harpy")
	if room in LARGE:
		foes.append_array(TROOPS)
		match room:
			Layout.GARDEN: foes.append_array(["weaver", "maw", "wisp"])
			Layout.FOUNDRY: foes.append_array(["hunter", "bomber", "bomber"])
			Layout.VAULT: foes.append_array(["prism", "wisp", "hunter"])
			Layout.CATHEDRAL: foes.append_array(["cantor", "harpy", "oracle"])
			Layout.MARSH: foes.append_array(["weaver", "maw", "hound"])
			Layout.FORTRESS: foes.append_array(["bastion", "hunter", "crusher"])
		pool.append_array(TROOPS)
	elif depth >= 4:
		foes[1] = TROOPS[depth % TROOPS.size()]
		foes[2] = TROOPS[(depth + 3) % TROOPS.size()]
		pool.append_array(TROOPS)
	var rng := _random(depth)
	var count := mini(14, 8 + floori(depth / 2.0)) - (2 if boss else 0)
	if room in LARGE:
		count = 19
	while foes.size() < count:
		foes.append(pool[rng.randi_range(0, pool.size() - 1)])
	for i in range(foes.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp: String = foes[i]
		foes[i] = foes[j]
		foes[j] = temp
	if boss:
		var variant := boss_type()
		foes.insert(3, Bosses.IDS[variant])
		if variant >= 3:
			foes[0] = LOCALS[variant - 3][0]
			foes[1] = LOCALS[variant - 3][1]
	# Keep the anchor group and the boss intact. Fill the flanks with lighter packs.
	var target := foes.size() + (4 if boss else 9)
	var escorts := ESCORT.duplicate()
	if room in LARGE:
		target = LARGE_COUNT
		escorts.append_array(WINGS[room - Layout.GARDEN])
	while foes.size() < target:
		foes.append(escorts[rng.randi_range(0, escorts.size() - 1)])
	# Spread specialists across the extra positions, keeping anchors and boss escorts intact.
	if room in LARGE:
		var pack: Array = SPECIALISTS[room - Layout.GARDEN].duplicate()
		if depth >= 7 or key_level >= 4:
			for id in MONSTERS:
				if id not in pack:
					pack.append(id)
		for i in pack.size():
			var pick := rng.randi_range(i, pack.size() - 1)
			var kind: String = pack[pick]
			pack[pick] = pack[i]
			foes[19 + floori(i * (target - 19.0) / pack.size())] = kind
		if room >= Layout.CATHEDRAL:
			# Move one of each local species into the nearest trio without
			# changing the roster, the seed sequence or the anchor group.
			var locals: Array = LOCALS[room - Layout.CATHEDRAL]
			for i in locals.size():
				var slot := 19 + i
				var source := foes.find(locals[i])
				foes[source] = foes[slot]
				foes[slot] = locals[i]
	elif not boss:
		if depth == 2:
			foes[-3] = "spinner"
			foes[-1] = "plague"
		else:
			var start := rng.randi_range(0, MONSTERS.size() - 1)
			for i in 4:
				foes[-1 - i * 2] = MONSTERS[(start + i) % MONSTERS.size()]
	return foes


func rank(id: String) -> int:
	return ranks.get(id, 0)


func max_life() -> int:
	return 100 + 25 * rank("heart") + Keystones.LIFE * seals[0]


func offers() -> Array[String]:
	var options: Array[String] = []
	for id in BLESSINGS:
		var cap: int = BLESSINGS[id][2]
		if (cap == 0 or rank(id) < cap) and (id != "ward" or depth >= 3):
			options.append(id)
	var rng := _random(depth + 1000)
	var choices: Array[String] = []
	while choices.size() < 3:
		choices.append(options.pop_at(rng.randi_range(0, options.size() - 1)))
	return choices


func advance(id: String, knight: CharacterBody3D, kills: int) -> void:
	assert(id in offers())
	if BLESSINGS[id][2] > 0:
		ranks[id] = rank(id) + 1
	ward = id == "ward"
	cache = id == "cache"
	# Store life in the original scale so changing talents never invalidates a checkpoint.
	var limit: int = knight.character.life_limit(max_life())
	life = mini(max_life(), roundi(float(knight.health + 25) * max_life() / limit))
	if id == "feast":
		life = max_life()
	slot = knight.weapon
	slain += kills
	legacy_floor = false
	depth += 1
