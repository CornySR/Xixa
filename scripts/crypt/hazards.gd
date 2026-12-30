extends Node3D

const Bosses := preload("res://scripts/crypt/bosses.gd")
const MonsterFields := preload("res://scripts/crypt/monster_fields.gd")
const BOLT := preload("res://assets/crypt/bolt.png")
const WARNING := preload("res://assets/crypt/warning.png")
const GLOW := preload("res://assets/world/glow.png")
const MAX_BOLTS := 96
const RADIUS := 1.65

var fields := MonsterFields.new()
var knight: CharacterBody3D
var bolts: Array[Sprite3D] = []
var idle: Array[Sprite3D] = []
var bounces: Array[int] = []
var sticky: Array[bool] = []
var velocities: Array[Vector3] = []
var burning := false
var delay := 3.5
var sigil: Sprite3D
var cleared := false
var mirror := false
var speed_scale := 1.0
var circles: Array[Dictionary] = []
var impact_time := 0.0
var impact_duration := 0.0
var poison_impact := false
var phases: Array[Dictionary] = []
var phase_time := 0.0
var ring: Sprite3D
var wave_radius := 0.0
var wave_hit := false


func _ready() -> void:
	add_child(fields)


static func warning(radius: float) -> Sprite3D:
	var circle := Sprite3D.new()
	circle.texture = WARNING
	circle.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	circle.pixel_size = radius * 2.0 / WARNING.get_width()
	circle.rotation.x = -PI / 2
	circle.position.y = 0.035
	circle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return circle


func burst(origin: Vector3, direction: Vector3, count: int, step: float, speed: float,
		reflect := false, web := false, fixed_lane := false) -> void:
	if cleared:
		return
	var available := mini(count, MAX_BOLTS - bolts.size())
	for i in available:
		var bolt: Sprite3D
		if idle.is_empty():
			bolt = Sprite3D.new()
			bolt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			bolt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(bolt)
		else:
			bolt = idle.pop_back()
		bolt.texture = GLOW if web or reflect else BOLT
		bolt.modulate = Color("a4ff52") if web else (Color("ef7bff") if reflect else Color.WHITE)
		bolt.pixel_size = 0.008 if web or reflect else 0.013
		bolt.position = origin
		bolt.show()
		bolts.append(bolt)
		bounces.append(2 if reflect else int(mirror and not web and not fixed_lane))
		sticky.append(web)
		velocities.append(direction.rotated(Vector3.UP, (i - (available - 1) * 0.5) * step) * speed * speed_scale)


func stop() -> void:
	cleared = true
	fields.set_physics_process(false)
	sigil = null
	circles.clear()
	impact_time = 0.0
	poison_impact = false
	phases.clear()
	ring = null
	set_physics_process(false)
	for child in get_children():
		child.queue_free()
	bolts.clear()
	idle.clear()
	velocities.clear()
	bounces.clear()
	sticky.clear()


func _physics_process(delta: float) -> void:
	if burning:
		_tick_sigil(delta)
	if not phases.is_empty():
		_tick_phase(delta)
	if not circles.is_empty():
		_tick_circles(delta)
	if bolts.is_empty():
		return
	var space := get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.new()
	ray.collision_mask = 1 | 2
	for i in range(bolts.size() - 1, -1, -1):
		var bolt := bolts[i]
		ray.from = bolt.position
		ray.to = ray.from + velocities[i] * delta
		var hit := space.intersect_ray(ray)
		if hit and hit.collider != knight and bounces[i] > 0:
			velocities[i] = velocities[i].bounce(hit.normal)
			bolt.position = hit.position + hit.normal * 0.03
			bounces[i] -= 1
		elif hit or ray.to.length_squared() > 10000:
			if hit and hit.collider == knight:
				if sticky[i]:
					knight.slowed = 1.65
				knight.take_damage(6 if sticky[i] else 8)
			bolt.hide()
			idle.append(bolt)
			bolts.remove_at(i)
			sticky.remove_at(i)
			bounces.remove_at(i)
			velocities.remove_at(i)
		else:
			bolt.position = ray.to


func mark_poison(point: Vector3) -> void:
	mark_floor(point, MonsterFields.TOXIC_RADIUS, 0.94, false, true)


func mark_floor(point: Vector3, radius := RADIUS, wait := 1.25, mortar := false, poison := false) -> void:
	if cleared or circles.size() >= 12:
		return
	var marker := warning(radius)
	marker.position = Vector3(point.x, 0.045, point.z)
	add_child(marker)
	var shell: Sprite3D
	if mortar or poison:
		shell = Sprite3D.new()
		shell.texture = GLOW if poison else BOLT
		if poison:
			shell.modulate = Color("9bff32")
			marker.modulate = shell.modulate
		shell.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		shell.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		shell.pixel_size = 0.024
		shell.position = marker.position + Vector3.UP * 4.5
		add_child(shell)
	circles.append({"marker": marker, "radius": radius, "left": wait, "duration": wait, "shell": shell, "poison": poison})


func danger() -> bool:
	if cleared:
		return false
	if fields.toxic:
		return true
	if sigil and sigil.position.distance_to(knight.position) < RADIUS:
		return true
	for item in circles:
		if item.marker.position.distance_to(knight.position) < item.radius:
			return true
	if ring:
		var gap := knight.position.distance_to(ring.position) - wave_radius
		return gap >= -0.5 and gap < 2.2
	return false


func _tick_circles(delta: float) -> void:
	# A player looking ahead cannot see the marks directly beneath them.
	# Report only the first shell currently threatening their position.
	impact_time = 0.0
	poison_impact = false
	for i in range(circles.size() - 1, -1, -1):
		var item: Dictionary = circles[i]
		var marker: Sprite3D = item.marker
		item.left -= delta
		marker.modulate = Color("9bff32") if item.poison else Color(1.7, 0.55, 0.36)
		marker.modulate.a = 0.72 + 0.27 * sin(item.left * 22.0)
		if item.shell:
			item.shell.position.y = 4.5 * (1.0 - (1.0 - item.left / item.duration) ** 2)
			if item.left > 0 and (impact_time == 0 or item.left < impact_time):
				var offset := knight.position - marker.position
				offset.y = 0
				if offset.length_squared() < item.radius * item.radius and fields.clear_path(marker.position, knight.position):
					impact_time = item.left
					impact_duration = item.duration
					poison_impact = item.poison
		if item.left <= 0:
			if item.shell:
				item.shell.queue_free()
				if item.poison:
					fields.poison(marker.position)
				else:
					get_node("../Remains").explosion(marker.position)
			if not item.poison and knight.position.y < 0.45 and knight.position.distance_to(marker.position) < item.radius:
				if not item.shell or fields.clear_path(marker.position, knight.position):
					knight.take_damage(18)
			marker.queue_free()
			circles.remove_at(i)


func begin_phase(route: int, point: Vector3, threshold: int) -> void:
	if cleared:
		return
	phases.append({"route": route, "origin": point, "threshold": threshold})
	if phases.size() == 1:
		_prepare_phase()


func _prepare_phase() -> void:
	var phase: Dictionary = phases[0]
	var origin: Vector3 = phase.origin
	var direction := origin.direction_to(knight.position)
	direction.y = 0.0
	phase.aim = direction.normalized() if direction.length_squared() > 0 else Vector3.FORWARD
	phase_time = 1.35
	match phase.route:
		3, 4, 5:
			Bosses.prepare(self, phase)
		0:
			var side: Vector3 = phase.aim.cross(Vector3.UP)
			for i in [-1, 0, 1]:
				mark_floor(knight.position + side * i * 3.2, 1.85, phase_time)
		1:
			ring = warning(1.0)
			ring.position = Vector3(origin.x, 0.05, origin.z)
			ring.modulate = Color(1.6, 0.5, 0.15)
			add_child(ring)
			wave_hit = false
			wave_radius = 1.0


func _tick_phase(delta: float) -> void:
	var phase: Dictionary = phases[0]
	phase_time -= delta
	if phase_time > 0:
		return
	if phase.route == 1:
		wave_radius += delta * (5.0 if phase.threshold == 2 else 6.5)
		ring.scale = Vector3(wave_radius, wave_radius, 1.0)
		var offset := knight.position - ring.position
		var distance := Vector2(offset.x, offset.z).length()
		if not wave_hit and knight.position.y < 0.45 and absf(distance - wave_radius) < 0.48:
			knight.take_damage(18)
			wave_hit = true
		if wave_radius < 19.0:
			return
		ring.queue_free()
		ring = null
	elif phase.route == 2:
		burst(phase.origin + Vector3.UP, phase.aim, 9 if phase.threshold == 2 else 13, 0.22, 4.7, true)
	elif phase.route >= 3 and not Bosses.advance(self, phase):
		return
	phases.pop_front()
	if not phases.is_empty():
		_prepare_phase()


func _tick_sigil(delta: float) -> void:
	delay -= delta
	if delay > 0:
		if sigil:
			sigil.modulate.a = 0.65 + 0.35 * sin(delay * 22)
		return
	if sigil:
		if knight.position.y < 0.45 and knight.position.distance_to(sigil.position) < RADIUS:
			knight.take_damage(16)
		sigil.queue_free()
		sigil = null
		delay = 3.5
	else:
		sigil = warning(RADIUS)
		sigil.position += Vector3(knight.position.x, 0, knight.position.z)
		add_child(sigil)
		delay = 1.15
