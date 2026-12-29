extends RefCounted

const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const EYES := preload("res://assets/crypt/ember_eyes.png")

var foe: CharacterBody3D
var player: CharacterBody3D
var hazards: Node3D
var eyes: Sprite3D
var link: MeshInstance3D
var ally: CharacterBody3D
var link_time := 0.0
var copies: Array[Sprite3D] = []
var raised := false
var salvo := 0
var interval := 0.0


func _init(enemy: CharacterBody3D) -> void:
	foe = enemy
	player = enemy.target
	hazards = enemy.hazards
	if foe.kind == "shade":
		eyes = Sprite3D.new()
		eyes.texture = EYES
		eyes.pixel_size = 0.021
		eyes.position.y = 1.42
		eyes.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		eyes.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		eyes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		eyes.hide()
		foe.add_child(eyes)


func prepare(distance: float) -> void:
	var start: Vector3 = foe.position + Vector3.UP
	match foe.kind:
		"jailer":
			foe.lock = start
			foe.knockback = Vector3.ZERO
			foe.sight = Arsenal.beam(foe, Vector3.UP, Vector3.UP + foe.aim * foe.reach, Color("ff982f"), 0.052)
		"mortar":
			foe.lock = Vector3(player.position.x, 0, player.position.z)
		"mason":
			foe.lock = foe.position + foe.aim * minf(distance * 0.55, 4.5)
		"shade":
			eyes.hide()
			foe.sprite.show()
		"illusionist":
			_mirrors()


func tick(delta: float) -> void:
	if eyes:
		var hidden: bool = foe.windup <= 0 and foe.recovery <= 0 and foe.rush <= 0 and foe.flash <= 0
		eyes.visible = hidden and foe.mark_time <= 0 and foe.frost_time <= 0
		foe.sprite.visible = not eyes.visible
	if is_instance_valid(link):
		link_time -= delta
		if link_time <= 0 or not is_instance_valid(ally) or ally.health <= 0 or not _bound():
			_unbind()
		else:
			var offset: Vector3 = ally.position - foe.position
			link.position = offset * 0.5 + Vector3.UP
			link.basis = Basis(Quaternion(Vector3.BACK, offset.normalized()))
			link.scale.z = offset.length()
	if salvo > 0:
		interval -= delta
		if interval <= 0:
			_shoot_wave()


func _shoot_wave() -> void:
	var start: Vector3 = foe.position + Vector3.UP * 0.87
	if foe.kind == "spinner":
		var turn := (6 - salvo) * (0.25 if foe.attacks % 2 else -0.25)
		hazards.burst(start, foe.aim.rotated(Vector3.UP, turn), 4, TAU / 4, 4.5)
		foe.sprite.frame = (6 - salvo) % 4
		interval = 0.145
	else:
		var count := 14
		var turn := 0.0 if salvo == 2 else PI / count
		hazards.burst(start, foe.aim.rotated(Vector3.UP, turn), count, TAU / count, 4.85 if salvo == 2 else 3.8)
		interval = 0.45
	salvo -= 1


func attack(distance: float) -> void:
	var start: Vector3 = foe.position + Vector3.UP * 0.87
	match foe.kind:
		"necromancer":
			if not raised and hazards.fields.raise_dead(foe.position):
				raised = true
			else:
				hazards.burst(start, foe.aim, 3, 0.34, 4.9)
		"priest":
			_protect()
			hazards.burst(start, foe.aim, 2 if ally else 3, 0.31, 4.8)
		"mason":
			if foe.attacks % 2 == 1 and distance > 3.2 and hazards.fields.raise_wall(foe.lock, foe.aim):
				return
			hazards.burst(start, foe.aim, 5, 0.32, 5.2)
		"shade":
			foe.rush = 0.32
		"colossus":
			if distance < 2.45 and foe._visible():
				player.take_damage(18)
		"leech":
			foe.rush = 0.51
			foe.velocity.y = 4.25
		"plague":
			hazards.burst(start, foe.aim, 3, 0.24, 4.0, false, true)
		"jailer":
			if is_instance_valid(foe.sight):
				foe.sight.queue_free()
			var ray := PhysicsRayQueryParameters3D.create(foe.lock, foe.lock + foe.aim * foe.reach, 1 | 2)
			var hit := foe.get_world_3d().direct_space_state.intersect_ray(ray)
			if hit and hit.collider == player:
				player.pull = -foe.aim * clampf((distance - 0.9) * 4.0, 0.0, 11.0)
				player.take_damage(7)
		"mortar":
			var side: Vector3 = foe.aim.cross(Vector3.UP)
			for i in [0, -1, 1]:
				var point: Vector3 = foe.lock + side * i * 2.3
				if hazards.fields.clear_path(foe.lock, point):
					hazards.mark_floor(point, 1.4, 0.85 + abs(i) * 0.34, true)
		"gunner", "spinner":
			salvo = 2 if foe.kind == "gunner" else 6
			_shoot_wave()
		"illusionist":
			hazards.burst(start, foe.aim, 3, 0.28, 4.85)
			for copy in copies:
				copy.frame = 5
				var direction := copy.position.direction_to(player.position + Vector3.UP)
				direction.y = 0
				hazards.burst(copy.position, direction.normalized(), 1, 0, 4.85)


func _mirrors() -> void:
	_dispel()
	for side in [-1, 1]:
		var point: Vector3 = foe.position + foe.aim.cross(Vector3.UP) * 2.15 * side
		if not hazards.fields.clear_path(foe.position, point):
			continue
		var copy: Sprite3D = foe.sprite.duplicate()
		copy.position = point + foe.sprite.position
		copy.modulate = Color(0.52, 0.74, 1.3, 0.78)
		copy.flip_h = true
		copy.frame = 4
		hazards.add_child(copy)
		copies.append(copy)


func _dispel() -> void:
	for copy in copies:
		copy.queue_free()
	copies.clear()


func _protect() -> void:
	_unbind()
	var best := 0
	for other in foe.get_parent().get_children():
		if other.kind in ["priest", "regent", "bomber"] or other.summoned or is_instance_valid(other.warded_by):
			continue
		if other.health > best and foe.position.distance_squared_to(other.position) < 49 and foe._visible(other):
			ally = other
			best = other.health
	if ally:
		ally.warded_by = foe
		ally.active = true
		link_time = 3.5
		link = Arsenal.beam(foe, Vector3.UP, Vector3.UP + Vector3.BACK, Color("ff2057"), 0.065)
		tick(0.0)


func _bound() -> bool:
	return ally.position.distance_squared_to(foe.position) < 81 and foe._visible(ally)


func _unbind() -> void:
	if is_instance_valid(ally):
		ally.warded_by = null
	ally = null
	if is_instance_valid(link):
		link.queue_free()
	link = null


func share(damage: int) -> int:
	if foe.health <= 0 or not is_instance_valid(ally) or not _bound():
		return damage
	var portion := mini(foe.health, floori(damage * 0.45))
	if portion > 0:
		foe.wound(portion, Vector3.ZERO)
	return damage - portion


func wounded(lethal: bool, interrupted: bool) -> void:
	if eyes:
		eyes.hide()
		foe.sprite.show()
	if not copies.is_empty():
		_dispel()
	if lethal or interrupted:
		salvo = 0
		_unbind()
	if lethal and not foe.summoned:
		match foe.kind:
			"plague":
				hazards.fields.poison(foe.position)
			"colossus":
				for i in 2:
					hazards.fields.summon("leech", foe.position)
