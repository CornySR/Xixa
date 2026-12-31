extends CharacterBody3D

signal casings_ejected(shell: bool, count: int)
signal fallen
signal impact(point: Vector3, direction: Vector3)
signal sound_requested(clip: AudioStream)

const Character := preload("res://scripts/progression/character.gd")
const Armory := preload("res://scripts/progression/armory.gd")
const Keystones := preload("res://scripts/progression/keystones.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const Weapon := Arsenal.Weapon
const RATTLE := preload("res://assets/crypt/rattle.wav")
const HURT := preload("res://assets/crypt/hurt.wav")
const SWING_TIME := Arsenal.CADENCE[Weapon.AXE]
const TAP_TICKS := 5
const STREAK_KILLS := 4
const STREAK_WINDOW := 2.5
const STREAK_SECONDS := 4

@onready var camera: Camera3D = $Eyes
@onready var flash: OmniLight3D = $Eyes/Flash

@onready var effects := $"../SkillEffects"

var character := Character.new()
var armory := Armory.new()
var pursuit_time := 0.0
var critical_time := 0.0
var health := 100
var max_health := 100
var axe_damage := 44
var pellet_damage := 10
var speed_factor := 1.0
var protection := 0
var incoming := 1.0
var reload_factor := 1.0
var key_critical := 0.0
var reload_bonus := 0.0
var reload_duration: float:
	get:
		return Arsenal.reload_seconds(weapon, armory.builds[weapon], reload_bonus, character.has("reload")) * reload_factor
var used_flask := false
var stone_time := 0.0
var fire_time := 0.0
var barrage_time := 0.0
var streak := 0
var streak_time := 0.0
var slowed := 0.0
var pull := Vector3.ZERO
var queued_slot := -1
var wants_reload := false
var weapon: Arsenal.Weapon = Weapon.SHOTGUN
var arsenal := Arsenal.new()
var loaded: int:
	get:
		return arsenal.rounds[weapon]
	set(value):
		arsenal.rounds[weapon] = value
var cooldown := 0.0
var reload_time := 0.0
var swing_pending := false
var stride := 0.0
var hurt_time := 0.0
var recoil := 0.0
var right_barrel := false
var hit_time := 0.0
var kill_time := 0.0
var equip_time := 0.0
var attack_ticks := 0
var has_fired := false


func apply_run(run) -> void:
	max_health = run.max_life()
	health = run.life
	refresh_limit(run.max_life())
	arsenal.fill(armory)
	barrage_time = Arsenal.CACHE_SECONDS if run.cache else 0
	weapon = run.slot as Arsenal.Weapon
	axe_damage += 14 * run.rank("edge")
	pellet_damage += 2 * run.rank("shot")
	speed_factor += 0.1 * run.rank("stride")
	protection = 2 * run.rank("armor")
	reload_bonus = 0.12 * run.rank("loader")
	incoming = 1.0 + 0.04 * maxi(0, run.key_level - 1)
	reload_factor = 1.0 - Keystones.RELOAD * run.seals[1] / 100.0
	key_critical = Keystones.CRITICAL * run.seals[2] / 100.0


func refresh_mods() -> void:
	for gun in range(1, Arsenal.CAPACITY.size()):
		var limit := Arsenal.capacity(gun, armory.builds[gun])
		arsenal.rounds[gun] = mini(arsenal.rounds[gun], limit)
		if arsenal.rounds[gun] == limit:
			arsenal.recovery[gun] = 0.0
	if weapon != Weapon.AXE:
		reload_time = minf(reload_time, reload_duration)
		if loaded >= Arsenal.capacity(weapon, armory.builds[weapon]):
			wants_reload = false
			reload_time = 0


func refresh_limit(base: int) -> void:
	if weapon != Weapon.AXE:
		reload_time = minf(reload_time, reload_duration)
	var limit := character.life_limit(base)
	if limit != max_health:
		health = maxi(1, roundi(float(health) * limit / max_health)) if health > 0 else 0
		max_health = limit


func look(motion: Vector2) -> void:
	rotate_y(-motion.x * 0.0026)
	camera.rotation.x = clampf(camera.rotation.x - motion.y * 0.0026, -1.32, 1.32)


func equip(slot: Arsenal.Weapon) -> void:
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
	attack_ticks = 0
	flash.light_energy = 0


func barrage(seconds: int) -> void:
	barrage_time += seconds
	arsenal.refill_magazines(armory)
	wants_reload = false
	reload_time = 0.0


func record_kill() -> void:
	streak_time = STREAK_WINDOW
	streak += 1
	if streak % STREAK_KILLS == 0:
		barrage(STREAK_SECONDS)


func request_attack() -> void:
	# Remember a single tap through the last five ticks of a gun's recovery.
	if weapon == Weapon.AXE:
		attack_ticks = 1
	elif equip_time <= 0 and not wants_reload:
		attack_ticks = TAP_TICKS


func reload() -> void:
	if weapon not in Arsenal.MAGAZINES:
		return
	if loaded < Arsenal.capacity(weapon, armory.builds[weapon]) and barrage_time <= 0 and reload_time <= 0:
		attack_ticks = 0
		if cooldown > 0:
			wants_reload = true
			return
		wants_reload = false
		reload_time = reload_duration
		if weapon == Weapon.SHOTGUN:
			casings_ejected.emit(true, Arsenal.capacity(weapon, armory.builds[weapon]) - loaded)
		sound_requested.emit(RATTLE)


func _physics_process(delta: float) -> void:
	if health <= 0:
		return
	arsenal.tick(self, delta)
	critical_time = maxf(critical_time - delta, 0)
	pursuit_time = maxf(pursuit_time - delta, 0)
	slowed = maxf(slowed - delta, 0)
	var move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := basis * Vector3(move.x, 0, move.y)
	var speed := (7.3 if Input.is_action_pressed("sprint") else 4.8) * speed_factor * (0.55 if slowed > 0 else 1.0)
	if pursuit_time > 0:
		speed *= 1.2
	velocity.x = direction.x * speed + pull.x
	velocity.z = direction.z * speed + pull.z
	pull = pull.move_toward(Vector3.ZERO, delta * 26.0)
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = 5.8
		stride += Vector2(velocity.x, velocity.z).length() * delta * 2.4
	else:
		velocity.y -= 17.0 * delta
	move_and_slide()
	camera.position.y = 1.52 + sin(stride * 2) * 0.027
	stone_time = maxf(0, stone_time - delta)
	fire_time = maxf(0, fire_time - delta)
	barrage_time = maxf(0, barrage_time - delta)
	streak_time = maxf(0, streak_time - delta)
	if streak_time <= 0:
		streak = 0
	hurt_time = maxf(hurt_time - delta, 0)
	hit_time = maxf(hit_time - delta, 0)
	kill_time = maxf(kill_time - delta, 0)
	cooldown = maxf(cooldown - delta, 0)
	equip_time = maxf(equip_time - delta, 0)
	recoil = maxf(recoil - delta * (15.0 if weapon == Weapon.RIVETER else 4.5), 0)
	if reload_time > 0:
		reload_time = maxf(0, reload_time - delta)
		if reload_time == 0:
			loaded = Arsenal.capacity(weapon, armory.builds[weapon])
	if swing_pending and cooldown <= SWING_TIME - 0.19:
		swing_pending = false
		_cleave()
		if queued_slot != -1:
			equip(queued_slot as Arsenal.Weapon)
			queued_slot = -1
	if cooldown <= 0 and reload_time <= 0:
		if wants_reload or (weapon in Arsenal.MAGAZINES and loaded == 0):
			reload()
		elif attack_ticks > 0 or Input.is_action_pressed("attack"):
			if weapon == Weapon.AXE:
				attack_ticks = 0
				swing_pending = true
				cooldown = SWING_TIME
				sound_requested.emit(Arsenal.SOUNDS[weapon])
			elif arsenal.delay[weapon] <= 0:
				_shoot()
	attack_ticks = maxi(0, attack_ticks - 1)
	flash.light_energy = maxf(recoil - 0.59, 0.0) * 22.0


func _shoot() -> void:
	if loaded <= 0:
		return
	attack_ticks = 0
	has_fired = true
	if weapon == Weapon.RIVETER:
		casings_ejected.emit(false, 1)
	elif weapon == Weapon.SHOTGUN:
		right_barrel = loaded % 2 == 1
	flash.light_color = Arsenal.TINT[weapon] if weapon != Weapon.SHOTGUN else Color(1, 0.6, 0.25)
	if armory.equipped[weapon][Armory.Slot.UNIQUE] != "":
		flash.light_color = Armory.COLORS[armory.grades[Armory.UNIQUE[weapon]]]
	arsenal.fire(self, weapon)


func _cleave() -> void:
	for enemy in get_parent().get_node("Enemies").get_children():
		var delta_pos: Vector3 = enemy.global_position - global_position
		var target := delta_pos + Vector3.UP
		if delta_pos.length() > 2.55 or -basis.z.dot(delta_pos.normalized()) < 0.48:
			continue
		var ray := PhysicsRayQueryParameters3D.create(camera.global_position, global_position + target, 1)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			effects.strike(enemy, axe_damage, delta_pos.normalized(), true)


func take_damage(amount: int) -> void:
	if hurt_time > 0 or health <= 0:
		return
	amount = roundi(amount * incoming)
	if character.has("resolve") and health * 2 < max_health:
		amount = roundi(amount * 0.75)
	health = maxi(0, health - maxi(1, amount - protection - (6 if stone_time > 0 else 0)))
	hurt_time = 0.55
	sound_requested.emit(HURT)
	if health == 0:
		fallen.emit()
