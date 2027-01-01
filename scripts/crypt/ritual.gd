extends RefCounted

enum Kind { MOON, CHEST, INVASION, GOBLIN, ARENA, SECRET }
const ICONS := preload("res://assets/crypt/rituals.png")
const NAMES := ["Blutmondhorde", "Verfluchte Truhe", "Dämoneninvasion", "Schatzgoblin", "Blutarena", "Geheimportal"]
const HINTS := ["Überstehe die Horde", "Überlebe 45 Sekunden", "Zerstöre drei Portale",
	"Erwische ihn in 18 Sekunden", "Besiege drei Wellen", "Zum Rissfürsten reisen"]
const COLORS := [Color("ff584d"), Color("e694ff"), Color("ff9752"), Color("ffe870"), Color("ff6380"), Color("c29aff")]
const WAVES := [
	["hound", "guard", "leech"],
	["guard", "cantor", "shade", "hound"],
	["bastion", "weaver", "crusher", "hound"],
]
const HORDE := ["guard", "hound", "leech", "guard"]
const SURVIVAL := ["guard", "hound", "cantor"]
const RANGE := 2.8
const REWARD := 25

var kind: int
var altar: Sprite3D
var offered := false
var requested := false
var running := false
var won := false
var pending: Array[String] = []
var guests: Array[CharacterBody3D] = []
var timer := 0.0
var interval := 0.0
var wave := 0
var age := 0.0
var near := false
var distance := 0.0
var prize_seed: int


func setup(run, region: int) -> void:
	prize_seed = hash([run.world_seed, run.depth, region, "ritual"])
	kind = posmod(prize_seed, NAMES.size())


func _offer(host: Node3D) -> void:
	var spot: Vector3 = host.site(6.5, 4.0)
	if spot == Vector3.INF:
		return
	offered = true
	altar = Sprite3D.new()
	altar.texture = ICONS
	altar.hframes = NAMES.size()
	altar.frame = kind
	altar.pixel_size = 0.017
	altar.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	altar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	altar.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	altar.position = spot + Vector3.UP * 1.08
	host.add_child(altar)
	host.room.hud.notify(NAMES[kind] + "   ·   Zur goldenen Raute")
	host.room._sound(host.room.CHIME)


func close() -> void:
	if is_instance_valid(altar):
		altar.queue_free()
		altar = null
	near = false


func tick(host: Node3D, delta: float) -> void:
	if not offered and host.room.kills >= 6:
		_offer(host)
	if altar:
		age += delta
		altar.position.y = 0.75 + 0.055 * sin(age * 3)
		var spot := Vector3(altar.position.x, 0, altar.position.z)
		distance = host.player.position.distance_to(spot)
		altar.modulate.a = smoothstep(0.35, 2.25, distance)
		near = distance <= RANGE and host.room.hazards.fields.clear_path(host.player.position, spot)
		if requested and near and not running:
			_start(host)
	requested = false
	if not running:
		return
	interval -= delta
	if kind == Kind.CHEST:
		timer -= delta
		if timer <= 0:
			_finish(host, true)
			return
	elif kind == Kind.GOBLIN and not guests.is_empty():
		timer -= delta
		if timer <= 0:
			var runner := guests.pop_back() as CharacterBody3D
			runner.queue_free()
			host.room.hud.total -= 1
			_finish(host, false)
			return
	if not pending.is_empty():
		if interval <= 0 and host.marks.is_empty():
			host.announce_guests()
			interval = 0.45
		return
	match kind:
		Kind.CHEST:
			if interval <= 0 and wave < 9 and guests.size() <= 4 and timer > 3:
				_queue(SURVIVAL)
		Kind.INVASION:
			if guests.is_empty():
				_finish(host, true)
			elif interval <= 0 and wave <= 4:
				for portal in guests:
					host.room.hazards.fields.summon("hound", portal.position)
				interval = 5.0
				wave += 1
		Kind.MOON:
			if wave == 4 and guests.is_empty():
				_finish(host, true)
			elif wave < 4 and interval <= 0 and guests.size() <= 4:
				_queue(HORDE)
		Kind.ARENA:
			if guests.is_empty():
				if wave == WAVES.size():
					_finish(host, true)
				elif distance <= 12.0 and interval <= 0:
					_queue(WAVES[wave])
		_:
			if guests.is_empty():
				_finish(host, true)


func _start(host: Node3D) -> void:
	if kind == Kind.SECRET and not _travel(host):
		host.room.hud.notify("Ziel blockiert   ·   Versuche es gleich erneut")
		return
	running = true
	host.room._sound(host.room.CHIME)
	host.room.hud.notify(HINTS[kind])
	if kind != Kind.ARENA:
		close()
	match kind:
		Kind.MOON: _queue(HORDE)
		Kind.CHEST:
			timer = 45.0
			_queue(SURVIVAL)
		Kind.INVASION: _queue(["rift", "rift", "rift"])
		Kind.GOBLIN:
			timer = 18.0
			_queue(["goblin"])
		Kind.ARENA: _queue(WAVES[0])
		Kind.SECRET: _queue(["lord"])


func _travel(host: Node3D) -> bool:
	# A shortcut into another wing of this very floor. No scene reload,
	# duplicate loot or return through a second copy of the dungeon.
	for cell in host.cells:
		if host.player.position.distance_squared_to(cell) < 225:
			continue
		var safe := true
		for enemy in host.enemies.get_children():
			if enemy.position.distance_squared_to(cell) < 25:
				safe = false
				break
		if safe and host._free(cell, 15.0):
			host.player.position = cell + Vector3.UP * 0.03
			host.player.velocity = Vector3.ZERO
			host.player.pull = Vector3.ZERO
			return true
	return false


func _queue(group: Array) -> void:
	pending.assign(group)
	wave += 1


func arrived(foe: CharacterBody3D, room: Control) -> void:
	guests.append(foe)
	pending.erase(foe.kind)
	room.hud.total += 1
	if kind == Kind.SECRET:
		room.hud.boss = foe
		room.hud.boss_name = "Der Rissfürst"
	if pending.is_empty():
		interval = 3.2 if kind == Kind.INVASION else (1.8 if kind == Kind.MOON else 3.5)


func _finish(host: Node3D, success: bool) -> void:
	running = false
	won = success
	close()
	pending.clear()
	if host.guest_pack:
		host.cancel_warning()
	host.rest = 3.0
	if won:
		host.room.reward_ritual(prize_seed)
	else:
		host.room.hud.notify("Der Schatzgoblin ist entkommen")
	host.room._check_gate()


func progress() -> String:
	match kind:
		Kind.CHEST, Kind.GOBLIN:
			return "%d s verbleiben" % ceili(timer)
		Kind.INVASION:
			return "%d / 3 Portale zerstört" % (3 - pending.size() - guests.size())
		Kind.MOON:
			return "Ansturm %d / 4" % wave
		Kind.ARENA:
			if distance > 12.0 and guests.is_empty() and pending.is_empty():
				return "Zurück zum Altar"
			return "Welle %d / 3" % wave
	return "Besiege den Rissfürsten"
