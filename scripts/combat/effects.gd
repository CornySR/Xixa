extends Node2D

const BLADE := preload("res://assets/combat/blade.png")
const EMBER := preload("res://assets/combat/ember.png")
const SWORD := preload("res://assets/combat/sword.png")
const CRYSTAL := preload("res://assets/combat/crystal.png")
const GLOW := preload("res://assets/world/glow.png")
const FONT := preload("res://assets/ui/NotoSerif-Regular.ttf")
const FIELD := Rect2(18, 54, 604, 338)

class Shot:
	var position: Vector2
	var velocity: Vector2
	var hits: Array[int] = []
	var damage: int
	var targets: int

	func _init(origin: Vector2, angle: float, speed: float, power: int, count: int) -> void:
		position = origin
		velocity = Vector2.from_angle(angle) * speed
		damage = power
		targets = count

var blades: Array[Shot] = []
var embers: Array[Shot] = []
var swords: Array[Vector2] = []
var crystals: Array[Vector2] = []
var numbers: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var ring_life := 0.0
var ring_center: Vector2
var orbit_angle := 0.0


func fire_ember(origin: Vector2, angle: float, speed: float) -> void:
	embers.append(Shot.new(origin, angle, speed, 9, 1))


func fire_blade(origin: Vector2, angle: float, damage: int, targets: int) -> void:
	blades.append(Shot.new(origin, angle, 342.0, damage, targets))


func burst(center: Vector2, color: Color, count: int) -> void:
	for i in count:
		var velocity := Vector2.from_angle(randf() * TAU) * randf_range(24.0, 98.0)
		sparks.append({"point": center, "speed": velocity, "life": randf_range(0.13, 0.31), "color": color})


func show_number(point: Vector2, text: String, color: Color) -> void:
	numbers.append({"point": point + Vector2(randf_range(-6, 6), -13), "text": text,
			"color": color, "life": 0.52})


func _physics_process(delta: float) -> void:
	ring_life -= delta
	for i in range(sparks.size() - 1, -1, -1):
		var spark := sparks[i]
		spark.life -= delta
		spark.point += spark.speed * delta
		if spark.life <= 0:
			sparks.remove_at(i)
	for i in range(numbers.size() - 1, -1, -1):
		var number := numbers[i]
		number.life -= delta
		number.point.y -= 27 * delta
		if number.life <= 0:
			numbers.remove_at(i)
	queue_redraw()


func _draw() -> void:
	for point in crystals:
		draw_texture(GLOW, point - Vector2(66, 66), Color(0.02, 0.97, 0.75, 0.09))
		draw_texture(CRYSTAL, point - Vector2(7, 8))
	if ring_life > 0.0:
		var radius := 54.0 * (1.0 - pow(ring_life / 0.28, 2))
		draw_arc(ring_center, radius, 0, TAU, 48, Color(1, 0.76, 0.27, ring_life * 2.8), 3)
		draw_arc(ring_center, radius * 0.92, 0, TAU, 48, Color(1, 0.96, 0.79, ring_life * 3), 1)
	for spark in sparks:
		draw_rect(Rect2(spark.point, Vector2.ONE * (1 + 6 * spark.life)), spark.color)
	for blade in blades:
		draw_set_transform(blade.position, blade.velocity.angle())
		draw_texture(BLADE, Vector2(-16, -8))
	for i in swords.size():
		draw_set_transform(swords[i], orbit_angle + TAU * i / swords.size() + PI * 0.45)
		draw_texture(SWORD, Vector2(-16, -7))
	draw_set_transform(Vector2.ZERO)
	for number in numbers:
		var point: Vector2 = number.point.round()
		var tint: Color = number.color
		tint.a = minf(1, number.life * 5)
		draw_string_outline(FONT, point, number.text, HORIZONTAL_ALIGNMENT_CENTER, 12, 10, 3, Color(0.04, 0.02, 0.1, tint.a))
		draw_string(FONT, point, number.text, HORIZONTAL_ALIGNMENT_CENTER, 12, 10, tint)
	# Gefährliche Geschosse liegen immer über Trefferanzeigen und Partikeln.
	for ember in embers:
		draw_texture(EMBER, ember.position - Vector2(11, 11))
