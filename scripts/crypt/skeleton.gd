extends CharacterBody3D

signal wounded(point: Vector3, direction: Vector3, lethal: bool, melee: bool, critical: bool, blast: bool)

enum Impact { FLESH, SHIELD, BREAK }

const BROKEN := preload("res://assets/crypt/bastion_broken.png")
const SKIRMISHERS := ["cantor", "weaver", "prism", "bell"]
const Visitors := preload("res://scripts/crypt/visitors.gd")
const RegionalMoves := preload("res://scripts/crypt/regional_moves.gd")
const Bosses := preload("res://scripts/crypt/bosses.gd")
const MonsterMoves := preload("res://scripts/crypt/monster_moves.gd")
const Elite := preload("res://scripts/crypt/elite.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const Hazards := preload("res://scripts/crypt/hazards.gd")
# Sprite, life, walk speed, attack range, wind-up, recovery, size.
const TYPES := {
	"guard": [preload("res://assets/crypt/skeleton.png"), 72, 1.8, 1.56, 0.58, 0.76, 1.0],
	"hound": [preload("res://assets/crypt/hound.png"), 42, 3.25, 4.65, 0.46, 0.9, 0.92],
	"cantor": [preload("res://assets/crypt/cantor.png"), 56, 1.65, 12.0, 0.83, 1.15, 1.0],
	"crusher": [preload("res://assets/crypt/crusher.png"), 142, 1.4, 2.45, 0.95, 1.1, 1.22],
	"oracle": [preload("res://assets/crypt/oracle.png"), 62, 1.9, 8.0, 0.95, 1.85, 1.0],
	"bastion": [preload("res://assets/crypt/bastion.png"), 84, 1.6, 1.9, 0.78, 1.06, 1.1],
	"harpy": [preload("res://assets/crypt/harpy.png"), 48, 2.85, 8.6, 0.68, 1.25, 1.0],
	"weaver": [preload("res://assets/crypt/weaver.png"), 49, 2.45, 10.0, 0.72, 1.85, 0.97],
	"bomber": [preload("res://assets/crypt/bomber.png"), 48, 3.65, 2.25, 0.8, 1.0, 0.95],
	"hunter": [preload("res://assets/crypt/hunter.png"), 68, 1.38, 22.0, 1.18, 1.82, 1.04],
	"maw": [preload("res://assets/crypt/maw.png"), 107, 1.28, 12.0, 1.16, 1.5, 1.13],
	"wisp": [preload("res://assets/crypt/wisp.png"), 53, 2.45, 10.0, 0.72, 1.4, 1.0],
	"prism": [preload("res://assets/crypt/prism.png"), 81, 1.72, 14.0, 0.95, 1.97, 1.0],
	"necromancer": [preload("res://assets/crypt/necromancer.png"), 78, 1.75, 12.5, 1.02, 2.3, 1.08],
	"priest": [preload("res://assets/crypt/priest.png"), 88, 1.9, 10.0, 0.84, 3.0, 1.03],
	"mason": [preload("res://assets/crypt/mason.png"), 82, 1.6, 11.0, 1.06, 2.0, 1.09],
	"shade": [preload("res://assets/crypt/shade.png"), 52, 3.75, 3.7, 0.59, 1.08, 1.0],
	"colossus": [preload("res://assets/crypt/colossus.png"), 174, 1.65, 2.1, 0.9, 1.3, 1.27],
	"leech": [preload("res://assets/crypt/leech.png"), 39, 3.1, 5.2, 0.51, 1.1, 0.9],
	"plague": [preload("res://assets/crypt/plague.png"), 62, 2.05, 5.5, 0.85, 1.75, 1.0],
	"jailer": [preload("res://assets/crypt/jailer.png"), 103, 1.93, 10.5, 1.05, 2.25, 1.14],
	"mortar": [preload("res://assets/crypt/mortar.png"), 73, 1.52, 16.0, 0.74, 2.8, 1.1],
	"gunner": [preload("res://assets/crypt/gunner.png"), 112, 1.7, 12.5, 1.08, 2.45, 1.16],
	"spinner": [preload("res://assets/crypt/spinner.png"), 70, 2.1, 10.0, 0.78, 2.0, 1.0],
	"illusionist": [preload("res://assets/crypt/illusionist.png"), 72, 1.8, 11.8, 1.05, 1.6, 1.0],
	"bell": [preload("res://assets/crypt/bell.png"), 68, 1.75, 12.5, 0.86, 2.1, 1.09],
	"sickle": [preload("res://assets/crypt/sickle.png"), 53, 3.1, 9.0, 0.68, 1.35, 1.0],
	"toad": [preload("res://assets/crypt/toad.png"), 83, 1.85, 11.0, 0.76, 2.5, 1.04],
	"mosquito": [preload("res://assets/crypt/mosquito.png"), 41, 3.7, 8.5, 0.54, 1.23, 0.92],
	"ballista": [preload("res://assets/crypt/ballista.png"), 89, 1.6, 18.0, 1.1, 2.15, 1.14],
	"ram": [preload("res://assets/crypt/ram.png"), 116, 2.35, 6.6, 0.84, 1.5, 1.18],
	"seraph": [preload("res://assets/crypt/seraph.png"), 388, 2.22, 12.0, 0.96, 1.1, 1.68],
	"matron": [preload("res://assets/crypt/matron.png"), 422, 1.8, 11.0, 1.05, 1.2, 1.64],
	"marshal": [preload("res://assets/crypt/marshal.png"), 435, 2.1, 11.0, 0.95, 1.14, 1.72],
	"regent": [preload("res://assets/crypt/regent.png"), 380, 2.05, 11.0, 0.92, 0.95, 1.58],
}

@onready var sprite: Sprite3D = $Body
var target: CharacterBody3D
var grid: AStarGrid2D
var hazards: Hazards
var kind: String
var moves: MonsterMoves
var summoned := false
var reinforcement := false
var guest := false
var warded_by: CharacterBody3D
var health: int
var max_health: int
var speed: float
var reach: float
var preparation: float
var rest: float
var variant := 0
var elite: Elite
var phase_route := -1
var next_phase := 2
var active := false
var windup := 0.0
var recovery := 0.0
var direct_path := false
var sprint := 0.95
var flank := 1.0
var shield_broken := false
var impact := Impact.FLESH
var flash := 0.0
var healed := 0.0
var stride := 0.0
var frost_time := 0.0
var frost_factor := 1.0
var mark_time := 0.0
var route_time := 0.0
var route := PackedVector2Array()
var route_index := 0
var route_goal := Vector2i.ZERO
var waypoint: Vector3
var knockback := Vector3.ZERO
var aim: Vector3
var rush := 0.0
var slam: Sprite3D
var attacks := 0
var sight: MeshInstance3D
var lock: Vector3


func _ready() -> void:
	flank = 1.0 if get_index() % 2 == 0 else -1.0
	# Stagger the first path query when an entire wing is alerted together.
	if grid.region.size.x > 40:
		route_time = (get_index() % 9) / 60.0
		waypoint = position


func configure(id: String, run, arena: Node3D, role := 0) -> void:
	kind = id
	target = arena.get_node("Knight")
	hazards = arena.get_node("Hazards")
	grid = arena.paths
	var profile: Array = TYPES[id] if TYPES.has(id) else Visitors.TYPES[id]
	var scale_life := 1.0 + minf(1.0, (run.depth - 1) * 0.035)
	if run.key_level:
		scale_life = (1.0 + 0.08 * (run.key_level - 1)) * (1.45 if role else 1.0)
		if is_boss():
			scale_life *= 1.35
			phase_route = run.route
	max_health = roundi(profile[1] * scale_life)
	health = max_health
	speed = profile[2] * (1.25 if run.has_effect(run.Curse.HASTE) else 1.0)
	reach = profile[3]
	preparation = profile[4]
	rest = profile[5] * (0.55 if run.has_effect(run.Curse.FRENZY) else 1.0)
	var size: float = profile[6]
	$Body.texture = profile[0]
	$Body.pixel_size *= size
	$Body.position.y *= size
	$Shadow.pixel_size *= size
	$Shape.shape = $Shape.shape.duplicate()
	$Shape.shape.height *= size
	$Shape.position.y *= size
	if kind in RegionalMoves.IDS:
		moves = RegionalMoves.new(self)
	elif kind in run.MONSTERS:
		moves = MonsterMoves.new(self)
	if role:
		elite = Elite.new()
		elite.setup(self, role)
	if is_boss():
		variant = run.boss_type()
		if variant >= 3:
			phase_route = variant
		$Body.modulate = _tint()
		active = true
	if is_boss() or kind in ["crusher", "bomber", "maw"]:
		slam = Hazards.warning(_radius())
		add_child(slam)
		slam.hide()


func is_boss() -> bool:
	return kind in Bosses.IDS


func _radius() -> float:
	if kind == "maw":
		return 2.1
	return 3.6 if is_boss() else 2.95


func threatens() -> bool:
	return slam and slam.visible and slam.global_position.distance_to(target.global_position) < _radius() and _visible()


func _tint() -> Color:
	if kind == "regent":
		return [Color.WHITE, Color(0.7, 1.4, 1.6), Color(1.4, 0.85, 0.45)][variant]
	if summoned:
		return Color(0.55, 1.42, 1.12)
	return Color.WHITE.lerp(Elite.COLORS[elite.kind], 0.35) if elite else Color.WHITE


func _physics_process(delta: float) -> void:
	if health <= 0 or target.health <= 0:
		return
	var distance := position.distance_to(target.position)
	frost_time = maxf(0, frost_time - delta)
	mark_time = maxf(0, mark_time - delta)
	route_time -= delta
	if not active:
		if distance > maxf(9.5, reach) or route_time > 0:
			return
		route_time = 0.2
		active = _visible()
		if not active:
			return
		route_time = 0
	if elite:
		elite.tick(delta, distance)
	flash -= delta
	healed -= delta
	recovery -= delta
	sprite.modulate = _tint()
	if mark_time > 0 and flash <= 0:
		sprite.modulate = Color(1.48, 0.71, 2.0)
	elif frost_time > 0 and flash <= 0:
		sprite.modulate = Color(0.52, 1.38, 1.9)
	if healed > 0:
		sprite.modulate = Color(0.38, 2.8, 1.2)
	if moves:
		moves.tick(delta)
	var move := Vector3.ZERO
	if kind == "rift":
		stride = fmod(stride + delta * 8.0, 6)
		sprite.frame = int(stride)
	elif kind == "goblin" and recovery <= 0:
		move = Visitors.flee(self)
		_walk(move, delta)
	elif rush > 0:
		rush -= delta
		move = aim * 10.0
		if distance < 1.13 and _visible():
			var before: int = target.health
			target.take_damage(21 if is_boss() else (9 if kind == "leech" else 11))
			if kind == "ram" and target.health < before:
				target.pull = aim * 10.0
			if kind == "leech" and target.health < before:
				health = mini(max_health, health + 2 * (before - target.health))
				healed = 0.25
			rush = 0
	elif windup > 0:
		windup = maxf(windup - delta, 0)
		sprite.modulate = Color(1.7, 0.78, 0.56)
		if windup == 0:
			_attack(distance)
			if health <= 0:
				return
	elif recovery <= 0:
		if distance < reach and _visible():
			windup = preparation
			aim = position.direction_to(target.position)
			aim.y = 0
			aim = aim.normalized()
			sprite.frame = 4
			if moves:
				moves.prepare(distance)
			if slam:
				slam.visible = kind == "maw" or distance < _radius()
				if kind == "maw":
					slam.global_position = Vector3(target.position.x, 0.05, target.position.z)
			if kind == "hunter":
				lock = position + Vector3.UP * 1.3
				knockback = Vector3.ZERO
				sight = Arsenal.beam(self, Vector3.UP * 1.3, Vector3.UP * 1.3 + aim * reach, Color("ff334d"), 0.028)
		else:
			if route_time <= 0:
				waypoint = _next_step()
				route_time = 0.15
			move = _pursue(delta, distance)
			_walk(move, delta)
	elif target.has_fired and kind in SKIRMISHERS and attacks > 0 and (not moves or moves.salvo == 0):
		move = aim.cross(Vector3.UP) * flank * speed
		_walk(move, delta)
	elif kind in ["harpy", "sickle", "mosquito"]:
		var side := 1.0 if attacks % 2 == 0 else -1.0
		move = aim.cross(Vector3.UP) * speed * side
		if kind == "mosquito" and distance < 5.0:
			move = -aim * speed
		stride = fmod(stride + delta * 9.0, 4)
		sprite.frame = int(stride)
	if flash > 0:
		_show_hit()
	elif sprite.offset != Vector2.ZERO:
		sprite.offset = Vector2.ZERO
	var leap_speed := velocity.y
	velocity = move * (frost_factor if frost_time > 0 else 1.0) + knockback
	if kind == "leech":
		velocity.y = leap_speed - delta * 17.0
	else:
		velocity.y = -1.0
	knockback = knockback.move_toward(Vector3.ZERO, delta * 21)
	move_and_slide()
	if rush > 0 and is_on_wall():
		rush = 0


func _walk(move: Vector3, delta: float) -> void:
	stride = fmod(stride + delta * move.length() * 3.3, 4)
	sprite.frame = int(stride)


func _pursue(delta: float, distance: float) -> Vector3:
	var move := position.direction_to(waypoint) * speed
	# Never rotate an A* waypoint. At corners go straight until clear again.
	if not direct_path or is_on_wall():
		return move
	if shield_broken:
		return move * 2.15
	if target.has_fired and distance <= 10.0 and distance > reach:
		match kind:
			"guard", "bastion", "crusher", "colossus":
				if sprint > 0:
					sprint -= delta
					return move * 2.15
			"hound", "leech", "shade":
				return move.rotated(Vector3.UP, 0.54 * flank) * 1.34
	return move


func _attack(distance: float) -> void:
	sprite.frame = 5
	recovery = rest
	attacks += 1
	if target.has_fired and kind in SKIRMISHERS:
		recovery *= 0.72
		flank = -flank
	if moves:
		moves.attack(distance)
		return
	if slam and slam.visible:
		slam.hide()
		if slam.global_position.distance_to(target.global_position) < _radius() and _visible():
			if kind == "bomber" or target.position.y < 0.45:
				target.take_damage(26 if is_boss() else 21)
		if kind == "bomber":
			get_parent().get_parent().get_node("Remains").explosion(position + Vector3.UP)
			wound(health, Vector3.UP)
		return
	var origin := position + Vector3.UP * 0.87
	match kind:
		"lord":
			Visitors.volley(self, origin)
		"weaver":
			hazards.burst(origin, aim, 1, 0, 7.6, false, true)
			hazards.burst(origin, aim, 4, 0.38, 4.1)
		"hunter":
			sight.queue_free()
			var ray := PhysicsRayQueryParameters3D.create(lock, lock + aim * reach, 1 | 2)
			var hit := get_world_3d().direct_space_state.intersect_ray(ray)
			if hit and hit.collider == target:
				target.take_damage(22)
		"wisp":
			hazards.burst(origin, aim, 3, 0.29, 6.7)
			_blink()
		"prism":
			hazards.burst(origin, aim, 5, 0.39, 5.2, true)
		"guard":
			if distance < 1.85 and _visible():
				target.take_damage(16)
		"hound":
			rush = 0.46
		"oracle":
			if not _heal():
				hazards.burst(origin, aim, 5, 0.28, 4.5)
		"cantor":
			# Alternate a central shot and an open middle lane.
			hazards.burst(origin, aim, 3 if attacks % 2 else 4, 0.32, 5.2)
		"bastion":
			if distance < 2.2 and _visible():
				target.take_damage(19)
		"harpy":
			hazards.burst(origin, aim, 7, 0.21, 4.2)
		"regent", "seraph", "matron", "marshal":
			Bosses.attack(self, origin)


func _blink() -> void:
	var shape := PhysicsShapeQueryParameters3D.new()
	shape.shape = $Shape.shape
	shape.collision_mask = 7
	for side in [1, -1]:
		var next: Vector3 = position + aim.cross(Vector3.UP) * side * 3.8
		shape.transform = Transform3D(Basis.IDENTITY, next + $Shape.position + Vector3.UP * 0.05)
		var ray := PhysicsRayQueryParameters3D.create(position + Vector3.UP, next + Vector3.UP, 1)
		var space := get_world_3d().direct_space_state
		if space.intersect_ray(ray).is_empty() and space.intersect_shape(shape, 1).is_empty():
			position = next
			break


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
	direct_path = _visible()
	if direct_path:
		route.clear()
		return end
	var origin := Vector2i((Vector2(position.x, position.z) * 2).round())
	var goal := Vector2i((Vector2(end.x, end.z) * 2).round())
	# Keep following an existing route until the goal or the enemy drifts from it.
	var here := Vector2(position.x, position.z)
	while route_index < route.size() and here.distance_squared_to(route[route_index]) < 0.08:
		route_index += 1
	if route_index >= route.size() or goal.distance_squared_to(route_goal) > 36 or here.distance_squared_to(route[route_index]) > 1.44:
		route = grid.get_point_path(origin, goal, true)
		route_index = 1
		route_goal = goal
	if route_index >= route.size():
		return end
	return Vector3(route[route_index].x, 0, route[route_index].y)


func _show_hit() -> void:
	if flash > 0.077:
		sprite.modulate = Color(1.6, 2.6, 3.6) if impact == Impact.SHIELD else Color(3.2, 2.35, 1.75)
	elif windup <= 0:
		sprite.modulate = Color(0.7, 1.5, 2.4) if impact == Impact.SHIELD else Color(2.4, 0.48, 0.41)
	# Only jolt the drawing. Keep the hitbox, warning lines and aim in place.
	sprite.offset = Vector2(0, roundf(flash * (16 if impact == Impact.SHIELD or is_boss() else 42)))


func wound(damage: int, direction: Vector3, interrupt := false, critical := false, blast := false) -> void:
	if health <= 0:
		return
	active = true
	impact = Impact.FLESH
	if kind == "bastion" and not shield_broken and windup <= 0 and recovery <= 0 and not interrupt:
		impact = Impact.SHIELD
		damage = maxi(1, roundi(damage * 0.25))
	if elite:
		damage = elite.absorb(damage)
	if is_instance_valid(warded_by):
		damage = warded_by.moves.share(damage)
	health -= damage
	if kind == "bastion" and not shield_broken and health > 0 and health * 2 <= max_health:
		shield_broken = true
		impact = Impact.BREAK
		sprite.texture = BROKEN
	if moves:
		moves.wounded(health <= 0, interrupt)
	while phase_route >= 0 and health > 0 and health * 3 <= max_health * next_phase:
		hazards.begin_phase(phase_route, position, next_phase)
		next_phase -= 1
	flash = 0.11
	_show_hit()
	if interrupt and windup > 0 and not slam:
		if is_instance_valid(sight):
			sight.queue_free()
		windup = 0
		recovery = 0.34
		sprite.frame = 0
	if kind == "bastion" and interrupt:
		recovery = rest
		sprite.frame = 5
	if kind != "rift" and not is_instance_valid(sight):
		knockback = direction * (0.8 if slam else 3.2)
	wounded.emit(position + Vector3.UP * $Body.position.y, direction, health <= 0, interrupt, critical, blast)
	if health <= 0:
		queue_free()
