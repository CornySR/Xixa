extends RefCounted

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


func fill(totals: Array) -> void:
	for i in range(1, rounds.size()):
		rounds[i] = mini(CAPACITY[i], totals[i])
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
	delay[slot] = CADENCE[slot] * (0.85 if knight.character.has("tempo") else 1.0)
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
			for i in 12:
				var spread := Vector2.ZERO if i < 3 else Vector2.from_angle(i * TAU / 9.0) * 0.095 * scatter
				var direction := camera.global_basis * Vector3(spread.x, spread.y * 0.72, -1)
				var hit := space.intersect_ray(_ray(origin, origin + direction * 45))
				if hit and hit.collider.collision_layer == 4:
					hits[hit.collider] = hits.get(hit.collider, 0) + knight.pellet_damage
				elif hit and i == 0:
					knight.impact.emit(hit.position, hit.normal)
			for enemy in hits:
				_damage(knight, enemy, hits[enemy], aim)
		Weapon.RIVETER:
			var drift := Vector2.from_angle(rounds[slot] * 2.4) * 0.011 * scatter if rounds[slot] % 3 else Vector2.ZERO
			var direction := camera.global_basis * Vector3(drift.x, drift.y, -1)
			var hit := space.intersect_ray(_ray(origin, origin + direction * 55))
			if hit and hit.collider.collision_layer == 4:
				_damage(knight, hit.collider, roundi(17 * power), aim)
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
				_damage(knight, hit.collider, roundi(112 * power), aim)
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


func tick(knight: CharacterBody3D, delta: float) -> void:
	for slot in range(1, delay.size()):
		delay[slot] = maxf(0, delay[slot] - delta)
	for i in range(missiles.size() - 1, -1, -1):
		var missile := missiles[i]
		var end := missile.position + trajectories[i] * 21.0 * delta
		var hit := knight.get_world_3d().direct_space_state.intersect_ray(_ray(missile.position, end))
		if hit:
			_explode(knight, hit.position + hit.normal * 0.04)
		elif end.length_squared() < 10000:
			missile.position = end
			continue
		missile.queue_free()
		missiles.remove_at(i)
		trajectories.remove_at(i)


func _explode(knight: CharacterBody3D, point: Vector3) -> void:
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
			knight.effects.strike(enemy, damage, point.direction_to(body), false, true)


func _damage(knight: CharacterBody3D, enemy: CharacterBody3D, amount: int, aim: Vector3) -> void:
	knight.effects.strike(enemy, amount, aim)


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
