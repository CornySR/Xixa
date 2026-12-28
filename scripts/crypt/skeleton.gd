extends CharacterBody3D

signal wounded(point: Vector3, direction: Vector3, lethal: bool)

const WINDUP := 0.58
const REACH := 1.85

@onready var sprite: Sprite3D = $Body
var target: CharacterBody3D
var grid: AStarGrid2D
var health := 72
var active := false
var windup := 0.0
var recovery := 0.0
var flash := 0.0
var stride := 0.0
var route_time := 0.0
var waypoint: Vector3
var knockback := Vector3.ZERO


func _physics_process(delta: float) -> void:
	if health <= 0 or target.health <= 0:
		return
	var distance := position.distance_to(target.position)
	route_time -= delta
	if not active:
		if distance > 9.5 or route_time > 0:
			return
		route_time = 0.2
		active = _visible()
		if not active:
			return
		route_time = 0
	flash -= delta
	recovery -= delta
	sprite.modulate = Color(2.4, 0.48, 0.41) if flash > 0 else Color.WHITE
	var move := Vector3.ZERO
	if windup > 0:
		windup = maxf(windup - delta, 0)
		sprite.modulate = Color(1.7, 0.78, 0.56)
		if windup == 0:
			if distance < REACH and _visible():
				target.take_damage(16)
			sprite.frame = 5
			recovery = 0.76
	elif recovery <= 0:
		if distance < 1.56 and _visible():
			windup = WINDUP
			sprite.frame = 4
		else:
			if route_time <= 0:
				waypoint = _next_step()
				route_time = 0.15
			move = position.direction_to(waypoint) * 1.8
			stride = fmod(stride + delta * 6.0, 4)
			sprite.frame = int(stride)
	velocity = move + knockback
	velocity.y = -1.0
	knockback = knockback.move_toward(Vector3.ZERO, delta * 21)
	move_and_slide()


func _visible() -> bool:
	var ray := PhysicsRayQueryParameters3D.create(position + Vector3.UP,
			target.position + Vector3.UP, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _next_step() -> Vector3:
	var end := Vector3(target.position.x, 0, target.position.z)
	if _visible():
		return end
	var origin := Vector2i((Vector2(position.x, position.z) * 2).round())
	var goal := Vector2i((Vector2(end.x, end.z) * 2).round())
	var path := grid.get_point_path(origin, goal, true)
	if path.size() < 2:
		return end
	return Vector3(path[1].x, 0, path[1].y)


func wound(damage: int, direction: Vector3, interrupt := false) -> void:
	if health <= 0:
		return
	active = true
	health -= damage
	flash = 0.11
	if interrupt and windup > 0:
		windup = 0
		recovery = 0.34
		sprite.frame = 0
	knockback = direction * 3.2
	wounded.emit(position + Vector3.UP * 1.12, direction, health <= 0)
	if health <= 0:
		queue_free()
