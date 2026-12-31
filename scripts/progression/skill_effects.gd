extends Node3D

const Character := preload("res://scripts/progression/character.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")

@onready var player: CharacterBody3D = $"../Knight"
@onready var enemies: Node3D = $"../Enemies"
@onready var remains: Node3D = $"../Remains"

var hits := 0
var bursts: Array[Dictionary] = []
var delayed: Array[Dictionary] = []
var spirit: Sprite3D
var lifetime := 0.0
var cooldown := 0.0
var rng := RandomNumberGenerator.new()


func strike(enemy: CharacterBody3D, damage: int, direction: Vector3, melee := false, blast := false, build := {}) -> void:
	if enemy.health <= 0:
		return
	var skills: Character = player.character
	var factor := skills.weapon_factor(player.health, player.max_health, enemy.mark_time > 0)
	if blast:
		factor *= skills.blast_power()
	var critical: bool = rng.randf() < skills.critical_chance() + player.key_critical + build.get("razor", 0) / 100.0
	if critical:
		factor *= 2.0 if skills.has("precision") else 1.5
		player.critical_time = 0.28
	enemy.wound(roundi(damage * factor), direction, melee, critical, blast)
	# Only a direct weapon kill advances the launcher. Its own explosions
	# retain their source even if the player switches guns during flight.
	if enemy.health <= 0 and not blast:
		player.arsenal.recover(player, Arsenal.Weapon.LAUNCHER, Arsenal.KILL_SECONDS)
	if enemy.health <= 0:
		player.kill_time = 0.17
	player.hit_time = 0.13
	if enemy.health > 0:
		var frost: int = build.get("ice", 0)
		if skills.has("chill"):
			frost = maxi(frost, 50 if skills.has("ice") else 25)
		if frost > 0:
			enemy.frost_time = 2.0
			enemy.frost_factor = 1.0 - frost / 100.0
		if skills.has("mark"):
			enemy.mark_time = 4.0
	if skills.has("lightning"):
		hits += 1
		if hits % 4 == 0:
			_zap(enemy.position + Vector3.UP, 7.0, 35, enemy)


func defeated(enemy: CharacterBody3D, count: int, critical: bool, blast: bool) -> void:
	var skills: Character = player.character
	skills.award(50 if enemy.is_boss() else 10)
	if player.health <= 0:
		return
	var close := player.position.distance_to(enemy.position) < 4.0
	var healing := 2 if skills.has("thirst") else 0
	if close and skills.has("feast"):
		healing += 4
	if enemy.mark_time > 0 and skills.has("drain"):
		healing += 4
	player.health = mini(player.health + healing, player.max_health)
	if skills.has("pursuit"):
		player.pursuit_time = 3.0
	if skills.collect_soul():
		_summon(enemy)
	var damage := 0
	if skills.has("nova") and close:
		damage += 28
	if skills.has("fuse") and count % 4 == 0:
		damage += 36
	if skills.has("chain") and blast:
		damage += 36
	if skills.has("grinder") and critical:
		damage += 65
	if damage > 0:
		bursts.append({"origin": enemy.position + Vector3.UP, "damage": damage})


func delayed_burst(point: Vector3, damage: int) -> void:
	delayed.append({"origin": point, "damage": damage, "time": 0.35})


func arc(origin: Vector3, damage: int, skip: CharacterBody3D) -> void:
	_zap(origin, 8.0, damage, skip)


func shards(origin: Vector3, count: int) -> void:
	# One shard per visible target. Secondary kills cannot create further volleys.
	for foe in enemies.get_children():
		var point: Vector3 = foe.position + Vector3.UP
		if foe.health <= 0 or point.distance_squared_to(origin) > 49 or not _clear(origin, point):
			continue
		var line := Arsenal.beam(self, origin, point, Color("ffac56"), 0.055)
		var tween := line.create_tween()
		tween.tween_property(line, "scale", Vector3(0.01, 0.01, 1), 0.18)
		tween.tween_callback(line.queue_free)
		foe.wound(38, origin.direction_to(point))
		count -= 1
		if count <= 0:
			break


func _physics_process(delta: float) -> void:
	for i in range(delayed.size() - 1, -1, -1):
		delayed[i].time -= delta
		if delayed[i].time <= 0:
			bursts.append(delayed.pop_at(i))
	# Bounded, iterative chain reactions. Every victim can enqueue just one burst.
	for i in mini(3, bursts.size()):
		var burst: Dictionary = bursts.pop_front()
		_burst(burst.origin, burst.damage)
	if spirit:
		_tick_spirit(delta)


func _burst(origin: Vector3, damage: int) -> void:
	var skills: Character = player.character
	remains.explosion(origin)
	for foe in enemies.get_children():
		var body: Vector3 = foe.position + Vector3.UP
		if foe.health > 0 and origin.distance_to(body) <= 3.0 * skills.blast_radius() and _clear(origin, body):
			foe.wound(roundi(damage * skills.blast_power()), origin.direction_to(body), false, false, true)


func _clear(origin: Vector3, point: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(origin, point, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _summon(enemy: CharacterBody3D) -> void:
	if not spirit:
		spirit = Sprite3D.new()
		spirit.hframes = 1
		spirit.modulate = Color(0.35, 1.5, 1.8, 0.72)
		spirit.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spirit.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spirit.pixel_size = 0.0075
		spirit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(spirit)
	spirit.texture = enemy.sprite.texture
	spirit.hframes = enemy.sprite.hframes
	spirit.frame = 0
	spirit.position = enemy.position + Vector3.UP
	lifetime = 15.0
	cooldown = 0.32


func _tick_spirit(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0:
		spirit.queue_free()
		spirit = null
		return
	var eyes: Vector3 = player.camera.global_position
	var follow: Vector3 = eyes + player.basis * Vector3(-1.9, 0.47 + sin(lifetime * 3) * 0.12, -2.35)
	var ray := PhysicsRayQueryParameters3D.create(eyes, follow, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit:
		follow = hit.position + hit.normal * 0.2
	spirit.position = spirit.position.lerp(follow, minf(delta * 6.0, 1.0))
	if not _clear(eyes, spirit.position):
		spirit.position = follow
	spirit.visible = eyes.distance_to(spirit.position) > 1.0
	cooldown -= delta
	if cooldown <= 0:
		cooldown = 0.85 if _zap(spirit.position, 13.0, 27) else 0.22
	spirit.frame = 5 if cooldown > 0.64 else int(lifetime * 6) % 4


func _zap(origin: Vector3, radius: float, damage: int, skip: CharacterBody3D = null) -> bool:
	var target: CharacterBody3D
	for foe in enemies.get_children():
		if foe == skip or foe.health <= 0:
			continue
		var point: Vector3 = foe.position + Vector3.UP
		var distance := point.distance_to(origin)
		if distance <= radius and _clear(origin, point):
			radius = distance
			target = foe
	if not target:
		return false
	var end := target.position + Vector3.UP
	var line := Arsenal.beam(self, origin, end, Color("7dfaff"), 0.065)
	var tween := line.create_tween()
	tween.tween_property(line, "scale", Vector3(0.01, 0.01, 1), 0.16)
	tween.tween_callback(line.queue_free)
	target.wound(damage, origin.direction_to(end))
	return true
