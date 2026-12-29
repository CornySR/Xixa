extends CharacterBody3D

signal fallen
signal impact(point: Vector3, direction: Vector3)
signal sound_requested(clip: AudioStream)

enum Weapon { AXE, SHOTGUN }

const SWING := preload("res://assets/crypt/swing.wav")
const BLAST := preload("res://assets/crypt/blast.wav")
const RATTLE := preload("res://assets/crypt/rattle.wav")
const HURT := preload("res://assets/crypt/hurt.wav")
const RELOAD_TIME := 0.88
const SWING_TIME := 0.55

@onready var camera: Camera3D = $Eyes
@onready var flash: OmniLight3D = $Eyes/Flash

var health := 100
var max_health := 100
var axe_damage := 44
var pellet_damage := 10
var speed_factor := 1.0
var protection := 0
var reload_duration := RELOAD_TIME
var queued_slot := -1
var wants_reload := false
var weapon := Weapon.SHOTGUN
var loaded := 2
var reserve := 10
var cooldown := 0.0
var reload_time := 0.0
var swing_pending := false
var stride := 0.0
var hurt_time := 0.0
var recoil := 0.0
var hit_time := 0.0
var equip_time := 0.0
var wants_attack := false


func apply_run(run) -> void:
	max_health = run.max_life()
	health = run.life
	loaded = mini(2, run.ammo)
	reserve = run.ammo - loaded
	weapon = run.slot as Weapon
	axe_damage += 14 * run.rank("edge")
	pellet_damage += 2 * run.rank("shot")
	speed_factor += 0.1 * run.rank("stride")
	protection = 2 * run.rank("armor")
	reload_duration -= 0.12 * run.rank("loader")


func look(motion: Vector2) -> void:
	rotate_y(-motion.x * 0.0026)
	camera.rotation.x = clampf(camera.rotation.x - motion.y * 0.0026, -1.32, 1.32)


func equip(slot: Weapon) -> void:
	if swing_pending:
		queued_slot = slot
		return
	if slot == weapon:
		return
	wants_reload = false
	weapon = slot
	reload_time = 0.0
	cooldown = 0.18
	equip_time = 0.18
	recoil = 0.0
	wants_attack = false


func reload() -> void:
	if weapon == Weapon.SHOTGUN and loaded < 2 and reserve > 0 and reload_time <= 0:
		if cooldown > 0:
			wants_reload = true
			return
		wants_reload = false
		reload_time = reload_duration
		sound_requested.emit(RATTLE)


func _physics_process(delta: float) -> void:
	if health <= 0:
		return
	var move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := basis * Vector3(move.x, 0, move.y)
	var speed := (7.3 if Input.is_action_pressed("sprint") else 4.8) * speed_factor
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = 5.8
		stride += Vector2(velocity.x, velocity.z).length() * delta * 2.4
	else:
		velocity.y -= 17.0 * delta
	move_and_slide()
	camera.position.y = 1.52 + sin(stride * 2) * 0.027
	hurt_time = maxf(hurt_time - delta, 0)
	hit_time = maxf(hit_time - delta, 0)
	cooldown = maxf(cooldown - delta, 0)
	equip_time = maxf(equip_time - delta, 0)
	recoil = maxf(recoil - delta * 4.5, 0)
	flash.light_energy = maxf(recoil - 0.59, 0.0) * 22.0
	if reload_time > 0:
		reload_time = maxf(0, reload_time - delta)
		if reload_time == 0:
			var shells := mini(2 - loaded, reserve)
			reserve -= shells
			loaded += shells
	if swing_pending and cooldown <= SWING_TIME - 0.19:
		swing_pending = false
		_cleave()
		if queued_slot != -1:
			equip(queued_slot as Weapon)
			queued_slot = -1
	if cooldown <= 0 and reload_time <= 0:
		if weapon == Weapon.SHOTGUN and loaded + reserve == 0:
			equip(Weapon.AXE)
		elif wants_reload or (weapon == Weapon.SHOTGUN and loaded == 0):
			reload()
		elif wants_attack or Input.is_action_pressed("attack"):
			if weapon == Weapon.AXE:
				swing_pending = true
				cooldown = SWING_TIME
				sound_requested.emit(SWING)
			else:
				_shoot()
	wants_attack = false


func _shoot() -> void:
	loaded -= 1
	cooldown = 0.49
	recoil = 1.0
	sound_requested.emit(BLAST)
	var hits := {}
	for i in range(12):
		# Drei zentrale Treffer und ein Streukreis mit gleichmäßigem Abstand.
		var spread := Vector2.ZERO
		if i >= 3:
			spread = Vector2.from_angle(i * TAU / 9.0) * 0.095
		var aim := camera.global_basis * Vector3(spread.x, spread.y * 0.72, -1)
		var ray := PhysicsRayQueryParameters3D.create(camera.global_position,
				camera.global_position + aim * 35, 1 | 4)
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit and hit.collider.collision_layer == 4:
			hits[hit.collider] = hits.get(hit.collider, 0) + pellet_damage
		elif hit and i == 0:
			impact.emit(hit.position, hit.normal)
	for enemy in hits:
		enemy.wound(hits[enemy], -camera.global_basis.z)
		hit_time = 0.13


func _cleave() -> void:
	for enemy in get_parent().get_node("Enemies").get_children():
		var delta_pos: Vector3 = enemy.global_position - global_position
		var target := delta_pos + Vector3.UP
		if delta_pos.length() > 2.55 or -basis.z.dot(delta_pos.normalized()) < 0.48:
			continue
		var ray := PhysicsRayQueryParameters3D.create(camera.global_position, global_position + target, 1)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			enemy.wound(axe_damage, delta_pos.normalized(), true)
			hit_time = 0.13


func take_damage(amount: int) -> void:
	if hurt_time > 0 or health <= 0:
		return
	health = maxi(0, health - maxi(1, amount - protection))
	hurt_time = 0.55
	sound_requested.emit(HURT)
	if health == 0:
		fallen.emit()
