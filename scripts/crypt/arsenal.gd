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
const CAPACITY := [0, 2, 36, 4, 3]
# Magazine change for conventional guns, recovery per shot for regenerating guns.
const RELOAD := [0.0, 0.70, 0.82, 2.0, 5.0]
const CADENCE := [0.55, 0.35, 0.075, 0.60, 0.55]
const MAGAZINES := [Weapon.SHOTGUN, Weapon.RIVETER]
const CHARGED := [Weapon.LANCE, Weapon.LAUNCHER]
const SOUL_COST := 25
const KILL_SECONDS := 1.0
const BARRAGE_RECOVERY := 1.25
const HEAT_PER_SHOT := 1.0 / 24.0
const COOL_DELAY := 0.25
const COOL_RATE := 0.55
const WARM := 0.5
const CRATE_SECONDS := 8
const CACHE_SECONDS := 15
const EMBER := preload("res://assets/crypt/ember.png")
const BOOM := preload("res://assets/crypt/detonation.wav")
const BLAST_RADIUS := 4.4

var rounds := [0, 0, 0, 0, 0]
var recovery := [0.0, 0.0, 0.0, 0.0, 0.0]
var heat := 0.0
var cool_wait := 0.0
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


func fill(armory: Armory) -> void:
	for i in range(1, rounds.size()):
		rounds[i] = capacity(i, armory.builds[i])
		recovery[i] = 0.0
	heat = 0.0
	cool_wait = 0.0


func refill_magazines(armory: Armory) -> void:
	for gun in MAGAZINES:
		rounds[gun] = capacity(gun, armory.builds[gun])


func heat_penalty() -> float:
	return clampf((heat - WARM) / (1.0 - WARM), 0.0, 1.0)


func spread() -> float:
	return lerpf(0.011, 0.095, heat_penalty())


func charge_seconds(knight: CharacterBody3D, gun: int) -> float:
	var seconds := reload_seconds(gun, knight.armory.builds[gun], knight.reload_bonus, knight.character.has("reload"))
	return seconds * knight.reload_factor / (BARRAGE_RECOVERY if knight.barrage_time > 0 else 1.0)


func recover(knight: CharacterBody3D, gun: int, seconds: float) -> void:
	var limit := capacity(gun, knight.armory.builds[gun])
	if rounds[gun] < limit:
		recovery[gun] += seconds / charge_seconds(knight, gun)
		var gained := floori(recovery[gun] + 0.000001)
		rounds[gun] = mini(limit, rounds[gun] + gained)
		recovery[gun] = maxf(0.0, recovery[gun] - gained)
	if rounds[gun] == limit:
		recovery[gun] = 0.0


func fire(knight: CharacterBody3D, slot: Weapon) -> void:
	rounds[slot] -= 1
	# Snapshot before damage. A kill can trigger a refill during this same shot.
	var last: bool = rounds[slot] == 0
	var build: Dictionary = knight.armory.builds[slot]
	delay[slot] = interval(slot, build, knight.character.has("tempo"))
	if slot == Weapon.RIVETER:
		heat = minf(1.0, heat + HEAT_PER_SHOT)
		cool_wait = COOL_DELAY
		delay[slot] *= 1.0 + 1.4 * heat_penalty()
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
				if hit and i in [3, 5, 7, 9]:
					_trace(knight, hit.position, Color("ffbe67"), 0.013)
				if hit and hit.collider.collision_layer == 4:
					hits[hit.collider] = hits.get(hit.collider, 0) + knight.pellet_damage
				elif hit and i == 0:
					knight.impact.emit(hit.position, hit.normal)
			for enemy in hits:
				_damage(knight, enemy, hits[enemy], aim, slot, build, last)
		Weapon.RIVETER:
			var drift := Vector2.from_angle(rounds[slot] * 2.4) * spread() * scatter if rounds[slot] % 3 else Vector2.ZERO
			var direction := camera.global_basis * Vector3(drift.x, drift.y, -1)
			var hit := space.intersect_ray(_ray(origin, origin + direction * 55))
			if hit and hit.collider.collision_layer == 4:
				_damage(knight, hit.collider, roundi(17 * power), aim, slot, build, last)
			elif hit:
				knight.impact.emit(hit.position, hit.normal)
			if hit:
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
				_damage(knight, hit.collider, roundi(112 * power * pierce), aim, slot, build, last)
			_trace(knight, ray.to, TINT[slot], 0.055)
		Weapon.LAUNCHER:
			var missile := Sprite3D.new()
			missile.texture = EMBER
			missile.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			missile.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			# Start the sprite at the muzzle, keeping the physics ray on the crosshair.
			missile.hide()
			missile.position = origin
			knight.get_parent().add_child(missile)
			missiles.append(missile)
			trajectories.append(aim)
			payloads.append({"build": build, "last": last, "origin": origin})
	if last and knight.barrage_time > 0 and slot in MAGAZINES:
		rounds[slot] = capacity(slot, knight.armory.builds[slot])


func tick(knight: CharacterBody3D, delta: float) -> void:
	if cool_wait > 0:
		cool_wait = maxf(0.0, cool_wait - delta)
	elif heat > 0:
		heat = maxf(0.0, heat - COOL_RATE * delta)
	for gun in CHARGED:
		recover(knight, gun, delta)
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
			var travel := end.distance_to(payloads[i].origin)
			missile.pixel_size = 0.012 * minf(travel / 2.8, 1.0)
			missile.offset = Vector2(30, -21) * (1.0 - smoothstep(0.0, 3.5, travel))
			missile.show()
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
	if enemy.is_boss():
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
