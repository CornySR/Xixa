extends RefCounted

# Event objectives do not enter the ordinary monster pool or its bestiary.
const TYPES := {
	"rift": [preload("res://assets/crypt/infernal_rift.png"), 86, 0.0, 0.0, 0.0, 0.0, 1.12],
	"goblin": [preload("res://assets/crypt/gold_runner.png"), 108, 4.2, 0.0, 0.0, 0.0, 0.88],
	"lord": [preload("res://assets/crypt/rift_lord.png"), 365, 2.4, 12.0, 0.91, 0.87, 1.35],
}


static func flee(foe: CharacterBody3D) -> Vector3:
	# Follow the walkable grid even around corners. Prefer a long escape
	# away from the player, with a second route if the first is blocked.
	if foe.route_time <= 0:
		foe.route_time = 0.6
		var point := Vector2(foe.position.x, foe.position.z)
		var away: Vector3 = foe.target.position.direction_to(foe.position)
		var best := -INF
		var goal := point
		for cell in foe.get_parent().get_parent().dungeon.clearings:
			var offset: Vector3 = cell - foe.position
			var score := away.dot(offset) - absf(offset.length() - 13.0) * 0.8
			if score > best:
				best = score
				goal = Vector2(cell.x, cell.z)
		foe.route = foe.grid.get_point_path(Vector2i((point * 2).round()), Vector2i((goal * 2).round()), true)
		foe.route_index = 1
	while foe.route_index < foe.route.size():
		var p: Vector2 = foe.route[foe.route_index]
		var direction := Vector3(p.x, 0, p.y) - foe.position
		if direction.length_squared() > 0.09:
			if foe.is_on_wall():
				return direction.normalized().rotated(Vector3.UP, foe.flank * 1.05) * foe.speed
			return direction.normalized() * foe.speed
		foe.route_index += 1
	return Vector3.ZERO


static func volley(foe: CharacterBody3D, origin: Vector3) -> void:
	var fierce: bool = foe.health * 2 <= foe.max_health
	if foe.attacks % 2:
		foe.hazards.burst(origin, foe.aim, 7 if fierce else 5, 0.29, 6.2)
		if fierce:
			foe.hazards.mark_floor(foe.target.position, 1.8, 1.3, true)
	else:
		var count := 16 if fierce else 12
		foe.hazards.burst(origin, foe.aim.rotated(Vector3.UP, PI / count), count, TAU / count, 4.7, true)
