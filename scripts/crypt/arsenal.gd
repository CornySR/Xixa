extends RefCounted

const Armory := preload("res://scripts/progression/armory.gd")

enum Weapon { AXE, SHOTGUN, RIVETER, LANCE, LAUNCHER }

const NAMES := ["Kriegsaxt", "Doppelflinte", "Nietensturm", "Seelenlanze", "Glutwerfer"]
const ART := [
	preload("res://assets/crypt/axe.png"), preload("res://assets/crypt/shotgun.png"),
	preload("res://assets/crypt/riveter.png"), preload("res://assets/crypt/lance.png"),
	preload("res://assets/crypt/launcher.png"),
]
const SOUNDS := [
	preload("res://assets/crypt/swing.wav"), preload("res://assets/crypt/blast.wav"),
	preload("res://assets/crypt/riveter.wav"), preload("res://assets/crypt/lance.wav"),
	preload("res://assets/crypt/launcher.wav"),
]
const TINT := [Color.WHITE, Color.WHITE, Color("ffd16a"), Color("57fff6"), Color("ff763f")]
const CAPACITY := [0, 2, 24, 4, 3]
const RELOAD := [0.0, 0.88, 1.15, 1.36, 1.5]
const CADENCE := [0.55, 0.49, 0.10, 0.83, 0.72]
const PICKUP := [0, 6, 24, 4, 3]
const MINIMUM := [0, 10, 48, 8, 6]
const CACHE := [0, 16, 48, 8, 6]
const EMBER := preload("res://assets/crypt/ember.png")
const BOOM := preload("res://assets/crypt/detonation.wav")
const BLAST_RADIUS := 4.4

var rounds := [0, 0, 0, 0, 0]
var spare := [0, 0, 0, 0, 0]
var delay := [0.0, 0.0, 0.0, 0.0, 0.0]
var missiles: Array[Sprite3D] = []
var trajectories: Array[Vector3] = []
var payloads: Array[Dictionary] = []
var impacts := [0, 0, 0, 0, 0]


static func capacity(slot: int, build: Dictionary) -> int:
	return CAPACITY[slot] + ceili(CAPACITY[slot] * build.drum / 100.0)


static func reload_seconds(slot: int, build: Dictionary, bonus: float, quick: bool) -> float:
	var scale := (0.8 if quick else 1.0) * (0.8 if build.breath > 0 else 1.0)
	return (RELOAD[slot] - bonus) * (1.0 - build.clip / 100.0) * scale


static func interval(slot: int, build: Dictionary, fast: bool) -> float:
	return CADENCE[slot] * (1.0 - build.vent / 100.0) * (0.85 if fast else 1.0)


static func multiplier(build: Dictionary) -> float:
	return (1.0 + build.rifling / 100.0) * (1.35 if build.breath > 0 else 1.0)


static func pellets(build: Dictionary) -> int:
	return 14 if build.breath else 12


func fill(totals: Array, armory: Armory) -> void:
	for i in range(1, rounds.size()):
		rounds[i] = mini(capacity(i, armory.builds[i]), totals[i])
		spare[i] = totals[i] - rounds[i]


func replenish() -> void:
	for i in range(1, rounds.size()):
		spare[i] += PICKUP[i]


func next_gun(slot: int) -> Weapon:
	for pool in [rounds, spare]:
		for offset in range(1, rounds.size()):
			var candidate := (slot + offset) % rounds.size()
			if pool[candidate] > 0:
				return candidate as Weapon
	return Weapon.AXE


func fire(knight: CharacterBody3D, slot: Weapon) -> void:
	rounds[slot] -= 1
	var build: Dictionary = knight.armory.builds[slot]
	delay[slot] = interval(slot, build, knight.character.has("tempo"))
	if knight.fire_time > 0:
		delay[slot] *= 0.75
	knight.cooldown = delay[slot]
	var scatter := 0.65 if knight.character.has("aim") else 1.0
	knight.recoil = 1.0
	knight.sound_requested.emit(SOUNDS[slot])
	var camera: Camera3D = knight.camera
	var origin := camera.global_position
	var aim := -camera.global_basis.z
	var power: float = knight.pellet_damage / 10.0
	var space := knight.get_world_3d().direct_space_state
	match slot:
		Weapon.SHOTGUN:
			var hits := {}
			var count := pellets(build)
			for i in count:
				var spread := Vector2.ZERO if i < 3 else Vector2.from_angle(i * TAU / (count - 3)) * 0.095 * scatter
				var direction := camera.global_basis * Vector3(spread.x, spread.y * 0.72, -1)
				var hit := space.intersect_ray(_ray(origin, origin + direction * 45))
				if hit and hit.collider.collision_layer == 4:
					hits[hit.collider] = hits.get(hit.collider, 0) + knight.pellet_damage
				elif hit and i == 0:
					knight.impact.emit(hit.position, hit.normal)
			for enemy in hits:
				_damage(knight, enemy, hits[enemy], aim, slot, build, rounds[slot] == 0)
		Weapon.RIVETER:
			var drift := Vector2.from_angle(rounds[slot] * 2.4) * 0.011 * scatter if rounds[slot] % 3 else Vector2.ZERO
			var direction := camera.global_basis * Vector3(drift.x, drift.y, -1)
			var hit := space.intersect_ray(_ray(origin, origin + direction * 55))
			if hit and hit.collider.collision_layer == 4:
				_damage(knight, hit.collider, roundi(17 * power), aim, slot, build, rounds[slot] == 0)
			elif hit:
				knight.impact.emit(hit.position, hit.normal)
			if hit and rounds[slot] % 2 == 0:
				_trace(knight, hit.position, Color("ffe595"), 0.014)
		Weapon.LANCE:
			var ray := _ray(origin, origin + aim * 80)
			var excluded: Array[RID] = []
			while true:
				var hit := space.intersect_ray(ray)
				if not hit:
					break
				if hit.collider.collision_layer == 1:
					ray.to = hit.position
					knight.impact.emit(hit.position, hit.normal)
					break
				excluded.append(hit.rid)
				ray.exclude = excluded
				var pierce: float = 1.0 + (excluded.size() - 1) * build.needle / 100.0
				_damage(knight, hit.collider, roundi(112 * power * pierce), aim, slot, build, rounds[slot] == 0)
			_trace(knight, ray.to, TINT[slot], 0.055)
		Weapon.LAUNCHER:
			var missile := Sprite3D.new()
			missile.texture = EMBER
			missile.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			missile.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			missile.pixel_size = 0.012
			missile.position = origin
			knight.get_parent().add_child(missile)
			missiles.append(missile)
			trajectories.append(aim)
			payloads.append({"build": build, "last": rounds[slot] == 0, "origin": origin})


func tick(knight: CharacterBody3D, delta: float) -> void:
	for slot in range(1, delay.size()):
		delay[slot] = maxf(0, delay[slot] - delta)
	for i in range(missiles.size() - 1, -1, -1):
		var missile := missiles[i]
		var end := missile.position + trajectories[i] * 21.0 * delta
		var hit := knight.get_world_3d().direct_space_state.intersect_ray(_ray(missile.position, end))
		if hit:
			_explode(knight, hit.position + hit.normal * 0.04, payloads[i])
		elif end.length_squared() < 10000:
			missile.position = end
			continue
		missile.queue_free()
		missiles.remove_at(i)
		trajectories.remove_at(i)
		payloads.remove_at(i)


func _explode(knight: CharacterBody3D, point: Vector3, payload := {}) -> void:
	var build: Dictionary = payload.get("build", knight.armory.builds[Weapon.LAUNCHER])
	if build.sun > 0:
		knight.effects.delayed_burst(point, build.sun)
	var arena := knight.get_parent()
	knight.sound_requested.emit(BOOM)
	arena.get_node("Remains").explosion(point)
	for enemy in arena.get_node("Enemies").get_children():
		var body: Vector3 = enemy.position + Vector3.UP
		var distance := body.distance_to(point)
		var reach: float = knight.character.blast_radius()
		if distance >= BLAST_RADIUS * reach:
			continue
		var ray := PhysicsRayQueryParameters3D.create(point, body, 1)
		if knight.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			var damage := roundi((152.0 - 26.0 * distance / reach) * knight.pellet_damage / 10.0)
			_damage(knight, enemy, damage, point.direction_to(body), Weapon.LAUNCHER, build,
					payload.get("last", false), payload.get("origin", knight.camera.global_position))


func _damage(knight: CharacterBody3D, enemy: CharacterBody3D, amount: int, aim: Vector3,
		slot: int, build: Dictionary, last: bool, origin := Vector3.INF) -> void:
	if enemy.health <= 0:
		return
	if origin == Vector3.INF:
		origin = knight.camera.global_position
	var center: Vector3 = enemy.position + Vector3.UP
	var distance := origin.distance_to(center)
	var bonus := 0
	if distance < 4.0:
		bonus += build.hollow
	if distance >= 7.0:
		bonus += build.scope
	if enemy.kind == "regent":
		bonus += build.titan
	if last:
		bonus += build.finale
	var damage := roundi(amount * multiplier(build) * (1.0 + bonus / 100.0))
	knight.effects.strike(enemy, damage, aim, false, slot == Weapon.LAUNCHER, build)
	impacts[slot] += 1
	if build.storm > 0 and impacts[slot] % 4 == 0:
		knight.effects.arc(center, build.storm, enemy)
	if build.fork > 0 and impacts[slot] % build.fork == 0:
		knight.effects.arc(center, 32, enemy)
	if enemy.health <= 0:
		if build.breath > 0:
			knight.effects.shards(center, build.breath)
		if build.vampire > 0 and knight.health > 0:
			knight.health = mini(knight.max_health, knight.health + build.vampire)


func _ray(origin: Vector3, end: Vector3) -> PhysicsRayQueryParameters3D:
	return PhysicsRayQueryParameters3D.create(origin, end, 1 | 4)


static func beam(parent: Node3D, start: Vector3, end: Vector3, color: Color, width: float) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, width, maxf(0.01, start.distance_to(end)))
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	mesh.material = material
	var line := MeshInstance3D.new()
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	line.mesh = mesh
	line.position = (start + end) / 2
	line.basis = Basis(Quaternion(Vector3.BACK, start.direction_to(end))) if start != end else Basis.IDENTITY
	parent.add_child(line)
	return line


func _trace(knight: CharacterBody3D, end: Vector3, color: Color, width: float) -> void:
	var origin: Vector3 = knight.camera.global_transform * Vector3(0.14, -0.24, -0.72)
	var line := beam(knight.get_parent(), origin, end, color, width)
	var tween := line.create_tween()
	tween.tween_property(line, "scale", Vector3(0.01, 0.01, 1), 0.14)
	tween.tween_callback(line.queue_free)
