extends CharacterBody3D

signal wounded(point: Vector3, direction: Vector3, lethal: bool, melee: bool)

const Hazards := preload("res://scripts/crypt/hazards.gd")
# Sprite, life, walk speed, attack range, wind-up, recovery, size.
const TYPES := {
	"guard": [preload("res://assets/crypt/skeleton.png"), 72, 1.8, 1.56, 0.58, 0.76, 1.0],
	"hound": [preload("res://assets/crypt/hound.png"), 42, 3.25, 4.65, 0.46, 0.9, 0.92],
	"cantor": [preload("res://assets/crypt/cantor.png"), 56, 1.65, 9.0, 0.83, 1.55, 1.0],
	"crusher": [preload("res://assets/crypt/crusher.png"), 142, 1.4, 2.45, 0.95, 1.1, 1.22],
	"oracle": [preload("res://assets/crypt/oracle.png"), 62, 1.9, 8.0, 0.95, 1.85, 1.0],
	"bastion": [preload("res://assets/crypt/bastion.png"), 84, 1.6, 1.9, 0.78, 1.06, 1.1],
	"harpy": [preload("res://assets/crypt/harpy.png"), 48, 2.85, 8.6, 0.68, 1.25, 1.0],
	"regent": [preload("res://assets/crypt/regent.png"), 380, 2.05, 11.0, 0.92, 0.95, 1.58],
}

@onready var sprite: Sprite3D = $Body
var target: CharacterBody3D
var grid: AStarGrid2D
var hazards: Hazards
var kind: String
var health: int
var max_health: int
var speed: float
var reach: float
var preparation: float
var rest: float
var variant := 0
var active := false
var windup := 0.0
var recovery := 0.0
var flash := 0.0
var healed := 0.0
var stride := 0.0
var route_time := 0.0
var waypoint: Vector3
var knockback := Vector3.ZERO
var aim: Vector3
var rush := 0.0
var slam: Sprite3D
var attacks := 0


func configure(id: String, run, arena: Node3D) -> void:
	kind = id
	target = arena.get_node("Knight")
	hazards = arena.get_node("Hazards")
	grid = arena.paths
	var profile: Array = TYPES[id]
	var curse: int = run.curse(run.depth)
	var scale_life := 1.0 + minf(1.0, (run.depth - 1) * 0.035)
	max_health = roundi(profile[1] * scale_life)
	health = max_health
	speed = profile[2] * (1.25 if curse == run.Curse.HASTE else 1.0)
	reach = profile[3]
	preparation = profile[4]
	rest = profile[5] * (0.55 if curse == run.Curse.FRENZY else 1.0)
	var size: float = profile[6]
	$Body.texture = profile[0]
	$Body.pixel_size *= size
	$Body.position.y *= size
	$Shadow.pixel_size *= size
	$Shape.shape = $Shape.shape.duplicate()
	$Shape.shape.height *= size
	$Shape.position.y *= size
	if kind == "regent":
		variant = run.boss_type()
		$Body.modulate = _tint()
		active = true
	if kind in ["regent", "crusher"]:
		slam = Hazards.warning(_radius())
		add_child(slam)
		slam.hide()


func _radius() -> float:
	return 3.6 if kind == "regent" else 2.95


func threatens() -> bool:
	return slam and slam.visible and position.distance_to(target.position) < _radius() and _visible()


func _tint() -> Color:
	if kind == "regent":
		return [Color.WHITE, Color(0.7, 1.4, 1.6), Color(1.4, 0.85, 0.45)][variant]
	return Color.WHITE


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
	healed -= delta
	recovery -= delta
	sprite.modulate = Color(2.4, 0.48, 0.41) if flash > 0 else _tint()
	if healed > 0:
		sprite.modulate = Color(0.38, 2.8, 1.2)
	var move := Vector3.ZERO
	if rush > 0:
		rush -= delta
		move = aim * 10.0
		if distance < 1.13 and _visible():
			target.take_damage(11 if kind == "hound" else 21)
			rush = 0
	elif windup > 0:
		windup = maxf(windup - delta, 0)
		sprite.modulate = Color(1.7, 0.78, 0.56)
		if windup == 0:
			_attack(distance)
	elif recovery <= 0:
		if distance < reach and _visible():
			windup = preparation
			aim = position.direction_to(target.position)
			aim.y = 0
			aim = aim.normalized()
			sprite.frame = 4
			if slam:
				slam.visible = distance < _radius()
		else:
			if route_time <= 0:
				waypoint = _next_step()
				route_time = 0.15
			move = position.direction_to(waypoint) * speed
			stride = fmod(stride + delta * speed * 3.3, 4)
			sprite.frame = int(stride)
	elif kind == "harpy":
		var side := 1.0 if attacks % 2 == 0 else -1.0
		move = aim.cross(Vector3.UP) * speed * side
		stride = fmod(stride + delta * 9.0, 4)
		sprite.frame = int(stride)
	velocity = move + knockback
	velocity.y = -1.0
	knockback = knockback.move_toward(Vector3.ZERO, delta * 21)
	move_and_slide()
	if rush > 0 and is_on_wall():
		rush = 0


func _attack(distance: float) -> void:
	sprite.frame = 5
	recovery = rest
	attacks += 1
	if slam and slam.visible:
		slam.hide()
		if distance < _radius() and target.position.y < 0.45 and _visible():
			target.take_damage(26 if kind == "regent" else 21)
		return
	var origin := position + Vector3.UP * 0.87
	match kind:
		"guard":
			if distance < 1.85 and _visible():
				target.take_damage(16)
		"hound":
			rush = 0.46
		"oracle":
			if not _heal():
				hazards.burst(origin, aim, 1, 0, 4.5)
		"cantor":
			hazards.burst(origin, aim, 1, 0, 5.2)
		"bastion":
			if distance < 2.2 and _visible():
				target.take_damage(19)
		"harpy":
			hazards.burst(origin, aim, 3, 0.24, 4.2)
		"regent":
			var furious := health * 2 <= max_health
			if variant == 1 and attacks % 2 == 1:
				var count := 24 if furious else 16
				hazards.burst(origin, aim, count, TAU / count, 4.4)
			elif variant == 2 and attacks % 2 == 1:
				rush = 0.65
			else:
				hazards.burst(origin, aim, 9 if furious else 5, 0.19, 5.6)
			if furious:
				recovery *= 0.62


func _heal() -> bool:
	var ally: CharacterBody3D
	var missing := 0
	for other in get_parent().get_children():
		if other == self or other.health <= 0 or other.max_health - other.health <= missing:
			continue
		if position.distance_to(other.position) <= 7.5 and _visible(other):
			ally = other
			missing = other.max_health - other.health
	if not ally:
		return false
	ally.health += mini(missing, 24)
	ally.healed = 0.36
	healed = 0.36
	return true


func _visible(other := target) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(position + Vector3.UP,
			other.position + Vector3.UP, 1)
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
	if kind == "bastion" and windup <= 0 and recovery <= 0 and not interrupt:
		damage = maxi(1, roundi(damage * 0.25))
	health -= damage
	flash = 0.11
	if interrupt and windup > 0 and not slam:
		windup = 0
		recovery = 0.34
		sprite.frame = 0
	if kind == "bastion" and interrupt:
		recovery = rest
		sprite.frame = 5
	knockback = direction * (0.8 if slam else 3.2)
	wounded.emit(position + Vector3.UP * $Body.position.y, direction, health <= 0, interrupt)
	if health <= 0:
		queue_free()
