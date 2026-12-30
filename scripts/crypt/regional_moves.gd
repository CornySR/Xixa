extends "res://scripts/crypt/monster_moves.gd"

const IDS := ["bell", "sickle", "toad", "mosquito", "ballista", "ram"]
const RAIL_OFFSET := 0.96
var rails: Array[MeshInstance3D] = []


func prepare(distance: float) -> void:
	match foe.kind:
		"ballista":
			foe.knockback = Vector3.ZERO
			for side in [-1, 1]:
				var offset: Vector3 = foe.aim.cross(Vector3.UP) * side * RAIL_OFFSET
				var origin := Vector3.UP * 0.87 + offset
				if hazards.fields.clear_path(foe.position, foe.position + offset):
					rails.append(Arsenal.beam(foe, origin, origin + foe.aim * foe.reach, Color("7afaff"), 0.035))
		"toad":
			foe.lock = player.position
		"mosquito":
			var lead := Vector3(player.velocity.x, 0, player.velocity.z) * minf(0.58, distance / 8.0)
			var direction: Vector3 = player.position + lead - foe.position
			direction.y = 0.0
			if not direction.is_zero_approx():
				foe.aim = direction.normalized()


func attack(distance: float) -> void:
	var start: Vector3 = foe.position + Vector3.UP * 0.87
	match foe.kind:
		"bell", "ballista":
			_clear_rails()
			salvo = 3
			_shoot_wave()
		"sickle":
			for side in [-1, 1]:
				var spread: Vector3 = foe.aim.cross(Vector3.UP) * side * 0.68
				if not hazards.fields.clear_path(foe.position, foe.position + spread):
					spread = Vector3.ZERO
				var aim: Vector3 = (foe.aim * maxf(2.0, distance * 0.62) - spread).normalized()
				hazards.burst(start + spread, aim, 2, 0.16, 5.4, true)
		"toad":
			hazards.mark_poison(foe.lock)
		"mosquito":
			hazards.burst(start, foe.aim, 3, 0.13, 8.5)
		"ram":
			foe.rush = 0.66


func _shoot_wave() -> void:
	var start: Vector3 = foe.position + Vector3.UP * 0.87
	if foe.kind == "bell":
		var turn: float = (salvo - 2) * (0.32 if foe.attacks % 2 else -0.32)
		hazards.burst(start, foe.aim.rotated(Vector3.UP, turn), 3, 0.2, 5.35)
		interval = 0.23
	else:
		for side in [-1, 1]:
			var offset: Vector3 = foe.aim.cross(Vector3.UP) * side * RAIL_OFFSET
			if hazards.fields.clear_path(foe.position, foe.position + offset):
				hazards.burst(start + offset, foe.aim, 1, 0, 9.0)
		interval = 0.14
	salvo -= 1


func wounded(lethal: bool, interrupted: bool) -> void:
	if lethal or interrupted:
		_clear_rails()
		salvo = 0


func _clear_rails() -> void:
	for rail in rails:
		rail.queue_free()
	rails.clear()
