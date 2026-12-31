extends RefCounted

signal changed

const Bosses := preload("res://scripts/crypt/bosses.gd")
const Armory := preload("res://scripts/progression/armory.gd")
const CAP := 999999999
const LIMIT := 9
const BREWS := [
	["Blutklee", "Heilt sofort bis zu 45 LP.", 2],
	["Steinhaut", "12 s lang 6 Schaden weniger pro Treffer.", 3],
	["Feueratem", "12 s lang 25 % kürzere Schusspausen.", 3],
]
const TRADES := [
	["Eisen kaufen", "4 Taler für 1 Eisen", -4, 1, 0],
	["Kräuter kaufen", "3 Taler für 1 Kraut", -3, 0, 1],
	["Eisen verkaufen", "1 Eisen für 2 Taler", 2, -1, 0],
	["Kräuter verkaufen", "1 Kraut für 1 Taler", 1, 0, -1],
]
const BESTIARY := {
	"guard": ["Skelettwächter", "Sprintet bei Schüssen los. Unterbrich seinen Hieb mit der Axt."],
	"hound": ["Höllenhund", "Kommt über die Flanke. Weiche beim Ansprung seitlich aus."],
	"cantor": ["Kantor", "Wechselt die Position. Die zweite Salve lässt die Mitte frei."],
	"weaver": ["Netzspinne", "Weiche erst dem Netz, dann dem Fächer aus."],
	"crusher": ["Brecher", "Springe über den Bodenschlag."],
	"oracle": ["Orakel", "Heilt Verbündete. Schalte es zuerst aus."],
	"regent": ["Regent", "Unter halbem Leben greift er schneller an."],
	"hunter": ["Scharfschütze", "Weiche aus, sobald der Zielstrahl steht."],
	"bomber": ["Pulverbalg", "Schieße vor der Explosion aus der Ferne."],
	"maw": ["Schlund", "Verlasse den Kreis unter deinen Füßen."],
	"wisp": ["Irrlicht", "Wechselt nach der Dreiersalve die Seite."],
	"prism": ["Prismenwächter", "Seine Kugeln prallen zweimal ab."],
	"bastion": ["Schildwacht", "Triff beim Ausholen. Ab halbem Leben stürmt sie ohne Schild."],
	"harpy": ["Nachtflügel", "Zieht nach der Salve zur Seite."],
	"necromancer": ["Nekromant", "Erweckt einen Gefallenen. Schalte ihn früh aus."],
	"priest": ["Blutpriester", "Fängt Schaden ab. Folge dem roten Band zu ihm."],
	"mason": ["Knochenbeschwörer", "Umlaufe seine Knochenwand oder warte, bis sie zerfällt."],
	"shade": ["Schattenläufer", "Achte auf rote Augen. Treffer verraten seinen Körper."],
	"colossus": ["Fleischkoloss", "Halte nach seinem Tod die Flinte für zwei Blutegel bereit."],
	"leech": ["Blutegel", "Springt und saugt Leben ab. Weiche seitlich aus."],
	"plague": ["Seuchenträger", "Lässt bei seinem Tod eine grüne Giftwolke zurück."],
	"jailer": ["Kettenwächter", "Verlasse die orange Linie, bevor er dich heranzieht."],
	"mortar": ["Bombardier", "Verlasse die Mitte und dann die seitlichen Zielkreise."],
	"gunner": ["Höllenkanonier", "Sein zweiter Ring trifft die Lücken des ersten."],
	"spinner": ["Knochenwirbler", "Wechsle die Seite, wenn sich die Spirale umkehrt."],
	"illusionist": ["Spiegelmagier", "Triff das goldene Original, um die Abbilder zu bannen."],
	"bell": ["Glockenrufer", "Die drei Fächer wandern seitwärts. Lauf gegen die Salve."],
	"sickle": ["Sichelflügel", "Schießt über Kreuz und gleitet danach zur Seite."],
	"toad": ["Giftkröte", "Verlasse den grünen Kreis, bevor die Blase platzt."],
	"mosquito": ["Sumpfmücke", "Zielt vor dich. Wechsle beim Aufleuchten die Richtung."],
	"ballista": ["Beinballiste", "Zwischen den beiden Ziellinien bleibt eine Lücke."],
	"ram": ["Sturmbock", "Weiche seitlich aus. Der Ansturm schleudert dich zurück."],
	"seraph": ["Blutseraph", "Bei der Blutorgel ist der goldene Mittelgang sicher."],
	"matron": ["Sumpfmutter", "Halte Abstand zu deinen letzten Schritten. Dort wächst Gift."],
	"marshal": ["Knochenmarschall", "Weiche beim Wechsel von Blau zu Orange erneut aus."],
}

var coins := 0
var iron := 0
var herbs := 0
var stock := [0, 0, 0]
var belt := 0
var slain := {}
var deepest := 0
# 0 = undiscovered, 1 = carried from the crypt, 2 = displayed in Haven.
var token := 0


func record(kind: String, count: int) -> void:
	if not BESTIARY.has(kind):
		return
	slain[kind] = mini(CAP, slain.get(kind, 0) + 1)
	coins = mini(CAP, coins + (10 if kind in Bosses.IDS else 1))
	if count % 3 == 0:
		iron = mini(CAP, iron + 1)
	if count % 4 == 0:
		herbs = mini(CAP, herbs + 1)
	changed.emit()


func clear_floor(depth: int, crypt: bool) -> void:
	deepest = mini(CAP, maxi(deepest, depth))
	if crypt and token == 0:
		token = 1
	changed.emit()


func arrive() -> bool:
	if token != 1:
		return false
	token = 2
	changed.emit()
	return true


func trade(index: int) -> bool:
	if index < 0 or index >= TRADES.size():
		return false
	var deal: Array = TRADES[index]
	if mini(coins + deal[2], mini(iron + deal[3], herbs + deal[4])) < 0:
		return false
	if maxi(coins + deal[2], maxi(iron + deal[3], herbs + deal[4])) > CAP:
		return false
	coins += deal[2]
	iron += deal[3]
	herbs += deal[4]
	changed.emit()
	return true


static func forge_cost(rank: int) -> Vector2i:
	return Vector2i(4, 2) * (rank + 1)


func forge(book: Armory, id: String) -> bool:
	if not Armory.MODS.has(id) or id in Armory.UNIQUE:
		return false
	var rank: int = book.grades.get(id, -1) + 1
	var cost := forge_cost(rank)
	if rank > 3 or coins < cost.x or iron < cost.y:
		return false
	if not book.collect(id, rank):
		return false
	coins -= cost.x
	iron -= cost.y
	changed.emit()
	return true


func brew(index: int) -> bool:
	if index < 0 or index >= BREWS.size() or stock[index] >= LIMIT or herbs < BREWS[index][2]:
		return false
	herbs -= BREWS[index][2]
	if stock[belt] == 0:
		belt = index
	stock[index] += 1
	changed.emit()
	return true


func equip(index: int) -> bool:
	if index < 0 or index >= BREWS.size() or stock[index] == 0:
		return false
	belt = index
	changed.emit()
	return true


func drink(player: CharacterBody3D) -> bool:
	if stock[belt] <= 0 or player.used_flask or player.health <= 0:
		return false
	match belt:
		0:
			if player.health >= player.max_health:
				return false
			player.health = mini(player.max_health, player.health + 45)
		1: player.stone_time = 12.0
		2: player.fire_time = 12.0
	player.used_flask = true
	stock[belt] -= 1
	changed.emit()
	return true


func snapshot() -> Dictionary:
	return {"coins": coins, "iron": iron, "herbs": herbs, "stock": stock.duplicate(),
			"belt": belt, "slain": slain.duplicate(), "deepest": deepest, "token": token}


static func _valid(value: Variant, maximum := CAP) -> bool:
	return (value is float or value is int) and value >= 0 and value <= maximum and value == floor(value)


func restore(data: Variant) -> bool:
	if not data is Dictionary or not data.get("slain") is Dictionary:
		return false
	for key in ["coins", "iron", "herbs", "deepest"]:
		if not _valid(data.get(key)):
			return false
	if not _valid(data.get("token"), 2) or not _valid(data.get("belt"), BREWS.size() - 1):
		return false
	if not data.get("stock") is Array or data.stock.size() != BREWS.size():
		return false
	for amount in data.stock:
		if not _valid(amount, LIMIT):
			return false
	for kind in data.slain:
		if not BESTIARY.has(kind) or not _valid(data.slain[kind]) or data.slain[kind] == 0:
			return false
	coins = int(data.coins)
	iron = int(data.iron)
	herbs = int(data.herbs)
	deepest = int(data.deepest)
	token = int(data.token)
	belt = int(data.belt)
	for i in stock.size():
		stock[i] = int(data.stock[i])
	slain.clear()
	for kind in data.slain:
		slain[kind] = int(data.slain[kind])
	return true
