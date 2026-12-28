extends Sprite2D

const SKINS := {
	"wraith": preload("res://assets/combat/wraith.png"),
	"cantor": preload("res://assets/combat/cantor.png"),
	"warden": preload("res://assets/combat/warden.png"),
}

var kind: String
var health: int
var max_health: int
var damage: int
var radius: float
var speed: float
var shot_delay := 0.0
var orbit_delay := 0.0
var hit_flash := 0.0
var repulsion := Vector2.ZERO
var volley := 0
var phase: float


func _init(type: String, stats: Dictionary, origin: Vector2, bonus: float) -> void:
	kind = type
	texture = SKINS[kind]
	position = origin
	health = stats.health
	max_health = health
	damage = stats.damage
	radius = stats.radius
	speed = stats.speed + bonus + randf_range(-3.0, 3.0)
	phase = randf_range(0, TAU)
	shot_delay = randf_range(1.0, 2.2)
	offset = Vector2(0, -12)


func advance(target: Vector2, delta: float) -> void:
	var direction := position.direction_to(target)
	var pace := speed
	if kind == "cantor" and position.distance_to(target) < 126.0:
		pace = 0.0
	position += (direction * pace + repulsion) * delta
	position = position.clamp(Vector2(36, 76), Vector2(604, 366))
	repulsion = Vector2.ZERO
	phase += delta * 6.0
	offset.y = -12.0 + roundf(sin(phase) * 1.5)
	orbit_delay -= delta
	hit_flash -= delta
	shot_delay -= delta
	if hit_flash > 0.0:
		modulate = Color(2.4, 2.4, 2.4)
	elif kind != "wraith" and shot_delay < 0.36:
		modulate = Color(1.9, 1.0, 0.85)
	else:
		modulate = Color.WHITE


func shoot(target: Vector2, effects: Node2D) -> void:
	if kind == "wraith" or shot_delay > 0.0:
		return
	var angle := position.angle_to_point(target)
	if kind == "cantor":
		for i in range(-1, 2):
			effects.fire_ember(position, angle + i * 0.24, 84.0)
		shot_delay = 3.4
	else:
		# Eine Lücke im Ring bleibt auch in der schnelleren zweiten Phase offen.
		var enraged := health <= max_health / 2
		for i in range(1, 18):
			effects.fire_ember(position, volley * 0.48 + i * TAU / 19, 74.0)
		if enraged:
			effects.fire_ember(position, angle, 119.0)
		shot_delay = 0.93 if enraged else 1.32
	volley += 1
