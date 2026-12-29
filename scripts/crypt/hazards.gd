extends Node3D

const BOLT := preload("res://assets/crypt/bolt.png")
const WARNING := preload("res://assets/crypt/warning.png")
const MAX_BOLTS := 64
const RADIUS := 1.65

var knight: CharacterBody3D
var bolts: Array[Sprite3D] = []
var bounces: Array[int] = []
var sticky: Array[bool] = []
var velocities: Array[Vector3] = []
var burning := false
var delay := 3.5
var sigil: Sprite3D
var cleared := false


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
		reflect := false, web := false) -> void:
	if cleared:
		return
	for i in mini(count, MAX_BOLTS - bolts.size()):
		var bolt := Sprite3D.new()
		bolt.texture = BOLT
		bolt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		bolt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		bolt.pixel_size = 0.013
		bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bolt.position = origin
		add_child(bolt)
		if web or reflect:
			bolt.texture = preload("res://assets/world/glow.png")
			bolt.modulate = Color("a4ff52") if web else Color("ef7bff")
			bolt.pixel_size = 0.008
		bolts.append(bolt)
		bounces.append(2 if reflect else 0)
		sticky.append(web)
		velocities.append(direction.rotated(Vector3.UP, (i - (count - 1) * 0.5) * step) * speed)


func stop() -> void:
	cleared = true
	sigil = null
	set_physics_process(false)
	for child in get_children():
		child.queue_free()
	bolts.clear()
	velocities.clear()
	bounces.clear()
	sticky.clear()


func _physics_process(delta: float) -> void:
	if burning:
		_tick_sigil(delta)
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
				knight.take_damage(6 if sticky[i] else 12)
			bolt.queue_free()
			bolts.remove_at(i)
			sticky.remove_at(i)
			bounces.remove_at(i)
			velocities.remove_at(i)
		else:
			bolt.position = ray.to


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
