extends RefCounted

const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const SKULL := preload("res://assets/crypt/skull.png")
const IDS := ["regent", "regent", "regent", "seraph", "matron", "marshal"]


static func attack(foe: CharacterBody3D, origin: Vector3) -> void:
	var furious: bool = foe.health * 2 <= foe.max_health
	var aim: Vector3 = foe.aim
	var hazards: Node3D = foe.hazards
	match foe.kind:
		"seraph":
			# The two wings cross at the locked target, then diverge.
			for side in [-1, 1]:
				var offset: Vector3 = aim.cross(Vector3.UP) * side * 0.95
				if not hazards.fields.clear_path(foe.position, foe.position + offset):
					offset = Vector3.ZERO
				var direction := (aim * 6.0 - offset).normalized()
				hazards.burst(origin + offset, direction, 7 if furious else 5, 0.17, 5.2)
		"matron":
			hazards.burst(origin, aim, 5 if furious else 3, 0.36, 5.8, false, true)
			hazards.burst(origin, aim, 14 if furious else 10, TAU / (14 if furious else 10), 3.2)
		"marshal":
			if foe.attacks % 2:
				hazards.burst(origin, aim, 6 if furious else 4, 0.52, 5.0, true)
			else:
				foe.rush = 0.64
		_:
			if foe.variant == 1 and foe.attacks % 2 == 1:
				var count := 28 if furious else 20
				hazards.burst(origin, aim, count, TAU / count, 4.4)
			elif foe.variant == 2 and foe.attacks % 2 == 1:
				foe.rush = 0.65
			else:
				hazards.burst(origin, aim, 13 if furious else 9, 0.18, 5.6)
	if furious:
		foe.recovery *= 0.62


# Markers live under Hazards so death, pause and leaving the arena work like
# ordinary shots. Each queued phase owns its own markers and locked aim.
static func prepare(hazards: Node3D, phase: Dictionary) -> void:
	phase.markers = []
	phase.wave = 0
	match phase.route:
		3:
			for side in [-1, 1]:
				var start := Vector3(side * 1.15, 0.05, -13.5)
				phase.markers.append(Arsenal.beam(hazards, start, start + Vector3.BACK * 25.0,
						Color("ffca47"), 0.095))
		4:
			hazards.mark_poison(hazards.knight.position)
			hazards.phase_time = 0.76
		5:
			phase.rays = []
			for x in [-6.6, 6.6]:
				for z in [-10.0, 9.0]:
					var skull := Sprite3D.new()
					skull.texture = SKULL
					skull.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
					skull.billboard = BaseMaterial3D.BILLBOARD_ENABLED
					skull.pixel_size = 0.025
					skull.position = Vector3(x, 0.9, z)
					skull.modulate = Color("7bddff")
					hazards.add_child(skull)
					phase.markers.append(skull)
			_crosshair(hazards, phase, Color("7bddff"))


static func _crosshair(hazards: Node3D, phase: Dictionary, tint: Color) -> void:
	phase.lock = hazards.knight.position
	for skull in phase.markers:
		skull.modulate = tint
		var origin := Vector3(skull.position.x, 0.06, skull.position.z)
		var aim := Vector3(phase.lock.x, 0.06, phase.lock.z) - origin
		if aim.is_zero_approx():
			aim = Vector3.FORWARD
		phase.rays.append(Arsenal.beam(hazards, origin, origin + aim.normalized() * 28, tint, 0.06))


static func advance(hazards: Node3D, phase: Dictionary) -> bool:
	var furious: bool = phase.threshold == 1
	phase.wave += 1
	match phase.route:
		3:
			# A fixed safe lane must stay clear even with the mirror modifier.
			if phase.wave <= (3 if furious else 2):
				for side in [-1, 1]:
					for i in 9:
						var x: float = side * (1.72 + i * 0.7)
						hazards.burst(Vector3(x, 0.9, -13.2), Vector3.BACK, 1, 0, 7.5, false, false, true)
				hazards.phase_time = 0.56 if phase.wave < (3 if furious else 2) else 3.4
				return false
		4:
			if phase.wave < (4 if furious else 3):
				hazards.mark_poison(hazards.knight.position)
				hazards.phase_time = 0.76
				return false
		5:
			for i in phase.markers.size():
				var ray: MeshInstance3D = phase.rays[i]
				hazards.burst(phase.markers[i].position, ray.basis.z, 5 if furious else 3, 0.13, 5.8)
				ray.queue_free()
			phase.rays.clear()
			if phase.wave == 1:
				_crosshair(hazards, phase, Color("ff9c5e"))
				hazards.phase_time = 1.0
				return false
	for marker in phase.markers:
		marker.queue_free()
	return true
