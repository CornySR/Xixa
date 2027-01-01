extends Node3D

# Only regular large floors use a reserve. Existing enemies never disappear
# or lose sight of the player to satisfy a pacing target.
const Ritual := preload("res://scripts/crypt/ritual.gd")
const Run := preload("res://scripts/crypt/run.gd")
const BEACON := preload("res://assets/crypt/breach.png")
const HORN := preload("res://assets/crypt/breach.wav")
const SIGIL := preload("res://assets/crypt/warning.png")
const MAX_ACTIVE := 12
const MAX_REINFORCEMENTS := 8
const WARNING := 1.6
const OFFSETS := [Vector3(-1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1)]

var ritual := Ritual.new()
var guest_pack := false
var room: Control
var player: CharacterBody3D
var enemies: Node3D
var cells: Array[Vector3]
var shape := CapsuleShape3D.new()
var rng := RandomNumberGenerator.new()
var pool: Array
var reserve: int
var packs := 0
var pace := 0.0
var rest := 0.0
var delay := 0.0
var idle := 0.0
var previous_health: int
var warning := 0.0
var marks: Array[Sprite3D] = []
var orders: Array[String] = []
var beacons: Array[Sprite3D] = []
var active := 0
var reinforcements := 0


func setup(level: Control) -> void:
	room = level
	player = level.knight
	enemies = level.crypt.get_node("Enemies")
	cells = level.crypt.dungeon.clearings
	shape.radius = 0.47
	shape.height = 2.5
	var run: Run = room.run
	reserve = run.reserve()
	previous_health = player.health
	var index: int = room.crypt.dungeon.theme
	ritual.setup(run, index)
	rng.seed = hash([run.world_seed, run.depth, index, "packs"])
	pool = Run.WINGS[index] + Run.SPECIALISTS[index]


func record_kill() -> void:
	pace = minf(6.0, pace + 1.0)
	idle = 0.0


func can_alert() -> bool:
	return not ritual.running and rest <= 0 and (marks.is_empty() or room.total - room.kills - reserve <= 7)


func tick(delta: float) -> void:
	pace = maxf(0.0, pace - delta * 0.68)
	idle += delta
	delay -= delta
	rest = maxf(0, rest - delta)
	if player.health < previous_health and room.kills >= 3:
		rest = maxf(rest, 3.8 if player.health <= player.max_health * 0.35 else 1.65)
	previous_health = player.health
	ritual.tick(self, delta)
	# Recount at decision time only, including summons and direct sight aggro.
	if not marks.is_empty():
		warning -= delta
		for mark in marks:
			mark.rotation.z += 2.4 * delta
			mark.modulate.a = 0.78 + 0.22 * cos(warning * 12)
		for beacon in beacons:
			beacon.frame = int((WARNING - warning) * 11) % beacon.hframes
		if warning <= 0:
			_release()
		return
	if ritual.running or delay > 0 or rest > 0 or reserve == 0 or room.kills < 3:
		return
	delay = 0.32
	_count()
	var fast := pace >= 3.0
	var threshold := 3 + packs * 6
	if room.kills < threshold and (active > 1 or idle < 4.0):
		return
	var count := mini(reserve, mini(4, mini(MAX_ACTIVE - active, MAX_REINFORCEMENTS - reinforcements)))
	if count < mini(reserve, 2) or (not fast and active > 5):
		return
	var group: Array[String] = []
	for i in count:
		var list := pool if i == 0 else Run.ESCORT
		group.append(list[rng.randi_range(0, list.size() - 1)])
	_announce(group)


func _count() -> void:
	active = 0
	reinforcements = 0
	for enemy in enemies.get_children():
		if enemy.health > 0 and enemy.active:
			active += 1
			if enemy.reinforcement:
				reinforcements += 1


func _free(point: Vector3, distance: float) -> bool:
	if player.position.distance_squared_to(point) < distance * distance:
		return false
	var fields: Node3D = room.hazards.fields
	return fields.vacant(shape, Transform3D(Basis.IDENTITY, point + Vector3.UP * 1.28))


# Score whole 4 m cells, checking physics only for competitive candidates.
func site(ideal: float, minimum: float, avoid: Array = []) -> Vector3:
	var best := INF
	var result := Vector3.INF
	var start := rng.randi_range(0, cells.size() - 1)
	for i in cells.size():
		var point := cells[(start + i) % cells.size()]
		var offset := point - player.position
		var distance := offset.length()
		if distance < minimum:
			continue
		var cost := absf(distance - ideal) + 3.0 * player.basis.z.dot(offset.normalized())
		if cost >= best:
			continue
		for other in avoid:
			if point.distance_squared_to(other) < 36.0:
				cost = INF
				break
		if cost < best and not room.hazards.fields.clear_path(player.position, point):
			cost += 5.0
		if cost < best and _free(point, minimum):
			best = cost
			result = point
	return result


func announce_guests() -> void:
	_count()
	if active >= MAX_ACTIVE:
		return
	var group: Array[String] = ritual.pending.slice(0, MAX_ACTIVE - active)
	if ritual.kind == Ritual.Kind.INVASION:
		var avoid := []
		for rift in ritual.guests:
			avoid.append(rift.position)
		for kind in group:
			var point := site(10.0, 7.5, avoid)
			if point == Vector3.INF:
				break
			_mark(point, kind)
			avoid.append(point)
		_start_warning(true)
	else:
		_announce(group, true)


func _announce(group: Array[String], extra := false) -> void:
	var center := site(11.5, 9.0)
	if center == Vector3.INF:
		return
	for offset in OFFSETS:
		if marks.size() == group.size():
			break
		var point: Vector3 = center + offset
		if _free(point, 7.0):
			_mark(point, group[marks.size()])
	_start_warning(extra)


func _start_warning(extra: bool) -> void:
	if not marks.is_empty():
		guest_pack = extra
		warning = WARNING
		room._sound(HORN)


func _mark(point: Vector3, kind: String) -> void:
	var ring := Sprite3D.new()
	ring.texture = SIGIL
	ring.pixel_size = 1.85 / SIGIL.get_width()
	ring.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.rotation.x = -PI / 2
	ring.position = point + Vector3.UP * 0.06
	ring.modulate = Color("ffa045")
	add_child(ring)
	marks.append(ring)
	orders.append(kind)
	var beacon := Sprite3D.new()
	beacon.texture = BEACON
	beacon.hframes = 6
	beacon.pixel_size = 0.024
	beacon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beacon.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	beacon.position = point + Vector3.UP * 0.89
	add_child(beacon)
	beacons.append(beacon)


func cancel_warning() -> void:
	for ring in marks:
		ring.queue_free()
	for beacon in beacons:
		beacon.queue_free()
	beacons.clear()
	marks.clear()
	orders.clear()
	warning = 0.0
	guest_pack = false


func _release() -> void:
	_count()
	var sent := 0
	for i in marks.size():
		var point := marks[i].position - Vector3.UP * 0.06
		# A warning reserves a location, never a guaranteed hit on the player.
		if active + sent >= MAX_ACTIVE or not _free(point, 5.5):
			continue
		if guest_pack:
			ritual.arrived(_spawn(orders[i], point), room)
		elif reinforcements + sent < MAX_REINFORCEMENTS:
			_spawn(orders[i], point)
			reserve -= 1
		else:
			continue
		sent += 1
	var extra := guest_pack
	cancel_warning()
	if extra:
		return
	if sent == 0:
		delay = 0.5
		return
	packs += 1
	delay = 1.0 if pace >= 3.0 else 2.9
	if packs % 3 == 0 and reserve > 0:
		rest = 3.0


func _spawn(kind: String, point: Vector3) -> CharacterBody3D:
	var foe: CharacterBody3D = room.GUARD.instantiate()
	foe.position = point
	foe.configure(kind, room.run, room.crypt)
	foe.active = true
	foe.reinforcement = not guest_pack
	foe.guest = guest_pack
	foe.recovery = room.hazards.fields.SUMMON_GRACE
	foe.wounded.connect(room._on_wound.bind(foe))
	enemies.add_child(foe)
	room.hazards.fields.arrival(point)
	return foe
