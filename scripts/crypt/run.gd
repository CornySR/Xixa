extends RefCounted

# Snapshot at the entrance. Only taking a blessing advances the run.
enum Layout { CRYPT, CLOISTER, ARENA, FORK }
enum Curse { NONE, HASTE, SHARDS, SIGILS, FRENZY }

const AREAS := ["Siegelgruft", "Frostgang", "Blutthron", "Aschenhallen"]
const CURSES := ["", "Hatz", "Scherben", "Brandmale", "Blutmond"]
const EFFECTS := [
	"", "Gegner bewegen sich 25 % schneller", "Besiegte Gegner schleudern Feuerkugeln",
	"Feuerrunen entstehen unter deinen Füßen", "Gegner greifen schneller wieder an",
]
const BOSSES := ["Der Blutregent", "Der Dornenregent", "Der Ascheregent"]
const BLESSINGS := {
	"edge": ["Knochenspalter", "+14 Schaden pro Axthieb", 5],
	"shot": ["Eisenhagel", "+2 Schaden pro Schrotkugel", 5],
	"leech": ["Blutdurst", "+3 Leben pro Todesstoß mit der Axt", 3],
	"heart": ["Riesenherz", "+25 maximales Leben", 4],
	"loader": ["Schnelllader", "0,12 s schneller nachladen", 4],
	"armor": ["Eisenhaut", "2 Schaden weniger pro Treffer", 3],
	"stride": ["Windschritt", "+10 % Lauftempo", 3],
	"feast": ["Seelenschmaus", "Leben vollständig auffüllen", 0],
	"cache": ["Pulverkammer", "+16 Patronen mitnehmen", 0],
	"ward": ["Schutzsiegel", "Nächste Ebene ohne Fluch", 0],
}

var world_seed := randi()
var depth := 1
var slain := 0
var life := 100
var ammo := 12
var slot := 1
var ranks := {}
var ward := false


func layout(at: int) -> Layout:
	if at % 3 == 0:
		return Layout.ARENA
	if at <= 2:
		return Layout.CRYPT if at == 1 else Layout.CLOISTER
	# Vary the two non-boss rooms between thrones without consecutive repeats.
	var rooms := [Layout.CRYPT, Layout.CLOISTER, Layout.FORK]
	return rooms[(world_seed + at + floori(at / 3.0)) % rooms.size()]


func boss_type() -> int:
	return floori((depth - 1) / 3.0) % BOSSES.size()


func curse(at: int) -> Curse:
	if at <= 3 or (ward and at == depth):
		return Curse.NONE
	var rng := _random(at - (at - 4) % 4)
	return (1 + (rng.randi() + at) % 4) as Curse


func _random(at: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + at * 7919
	return rng


func lineup() -> Array:
	if depth == 1:
		return ["guard", "guard", "guard", "hound", "guard", "hound", "cantor", "guard"]
	var boss := layout(depth) == Layout.ARENA
	var foes := ["guard", "hound", "cantor", "crusher", "hound", "guard", "oracle"]
	var pool := ["hound", "guard", "cantor", "crusher", "guard", "hound"]
	if depth >= 5:
		foes[5] = "bastion"
		pool.append("bastion")
	if depth >= 8:
		foes[4] = "harpy"
		pool.append("harpy")
	var rng := _random(depth)
	var count := mini(14, 8 + floori(depth / 2.0)) - (2 if boss else 0)
	while foes.size() < count:
		foes.append(pool[rng.randi_range(0, pool.size() - 1)])
	for i in range(foes.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp: String = foes[i]
		foes[i] = foes[j]
		foes[j] = temp
	if boss:
		foes.insert(3, "regent")
	return foes


func rank(id: String) -> int:
	return ranks.get(id, 0)


func max_life() -> int:
	return 100 + 25 * rank("heart")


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
	life = mini(max_life(), knight.health + 25)
	if id == "feast":
		life = max_life()
	ammo = maxi(10, knight.loaded + knight.reserve) + (16 if id == "cache" else 0)
	slot = knight.weapon
	slain += kills
	depth += 1
