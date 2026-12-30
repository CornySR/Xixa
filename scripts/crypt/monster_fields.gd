extends Node3D

# Effects that outlive the caster share the room's pause and portal cleanup.
signal summoned(kind: String, point: Vector3)

const WALL := preload("res://assets/crypt/bonewall.png")
const GAS := preload("res://assets/crypt/bile.png")
const SIGIL := preload("res://assets/crypt/warning.png")
const TOXIC_RADIUS := 1.75
const MAX_SUMMONS := 6
const SUMMON_GRACE := 0.7
const WALL_SIZE := Vector3(2.48, 1.7, 0.24)

var corpses: Array[Dictionary] = []
var clouds: Array[Dictionary] = []
var walls: Array[Dictionary] = []
var wall_box := BoxShape3D.new()
var living := 0
var toxic := false


func _init() -> void:
	wall_box.size = WALL_SIZE


func clear_path(a: Vector3, b: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(a + Vector3.UP, b + Vector3.UP, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _vacant(shape: Shape3D, at: Transform3D) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = at
	query.collision_mask = 7
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _surface(texture: Texture2D, width: float) -> Sprite3D:
	var effect := Sprite3D.new()
	effect.texture = texture
	effect.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	effect.pixel_size = width / texture.get_width()
	effect.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return effect


func remember(foe: CharacterBody3D) -> void:
	if foe.summoned or foe.elite or foe.is_boss() or foe.kind in ["colossus", "necromancer", "bomber"]:
		return
	if corpses.size() >= 12:
		corpses.pop_front()
	corpses.append({"kind": foe.kind, "point": Vector3(foe.position.x, 0, foe.position.z)})


func raise_dead(origin: Vector3) -> bool:
	for i in range(corpses.size() - 1, -1, -1):
		var spot: Vector3 = corpses[i].point
		if origin.distance_squared_to(spot) < 121 and clear_path(origin, spot):
			if summon(corpses[i].kind, spot):
				corpses.remove_at(i)
				return true
	return false


func summon(kind: String, origin: Vector3) -> bool:
	if living >= MAX_SUMMONS:
		return false
	var shape := CapsuleShape3D.new()
	shape.radius = 0.43
	shape.height = 2.45
	var knight: CharacterBody3D = get_parent().knight
	for i in 17:
		var offset := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 8.0) * (1.0 if i <= 8 else 1.85)
		var point := Vector3(origin.x, 0, origin.z)
		if i:
			point += offset
		if knight.position.distance_squared_to(point) < 1.8 or not clear_path(origin, point):
			continue
		if _vacant(shape, Transform3D(Basis.IDENTITY, point + Vector3.UP * 1.26)):
			living += 1
			summoned.emit(kind, point)
			_arrival(point)
			return true
	return false


func _arrival(point: Vector3) -> void:
	var mark := _surface(SIGIL, 1.65)
	mark.position = point + Vector3.UP * 0.04
	mark.rotation.x = -PI / 2
	mark.modulate = Color("51ffcf")
	add_child(mark)
	var rise := mark.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	rise.tween_property(mark, "position:y", 1.65, SUMMON_GRACE)
	rise.parallel().tween_property(mark, "modulate:a", 0.0, SUMMON_GRACE)
	rise.tween_callback(mark.queue_free)


func _wall_art(point: Vector3, aim: Vector3) -> Sprite3D:
	if walls.size() >= 3 or aim.is_zero_approx():
		return null
	var at := Transform3D(Basis.looking_at(aim, Vector3.UP), Vector3(point.x, 0.88, point.z))
	if not _vacant(wall_box, at):
		return null
	var art := _surface(WALL, WALL_SIZE.x)
	art.transform = at
	return art


func preview_wall(point: Vector3, aim: Vector3) -> Sprite3D:
	var hint := _wall_art(point, aim)
	if not hint:
		return null
	hint.position.y = -0.82
	hint.modulate = Color(1.7, 0.55, 0.3, 0.85)
	add_child(hint)
	return hint


func raise_wall(point: Vector3, aim: Vector3) -> bool:
	# Check again after the warning. Someone may have crossed the spot.
	var art := _wall_art(point, aim)
	if not art:
		return false
	var wall := StaticBody3D.new()
	wall.add_to_group("bone_walls")
	wall.transform = art.transform
	var shape := CollisionShape3D.new()
	shape.shape = wall_box
	wall.add_child(shape)
	art.transform = Transform3D.IDENTITY
	art.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	wall.add_child(art)
	add_child(wall)
	walls.append({"body": wall, "art": art, "left": 2.65})
	return true


func poison(point: Vector3) -> void:
	if clouds.size() >= 6:
		return
	var cloud := _surface(SIGIL, 2 * TOXIC_RADIUS)
	cloud.position = Vector3(point.x, 0.052, point.z)
	cloud.rotation.x = -PI / 2
	cloud.modulate = Color("a6ff37")
	add_child(cloud)
	var mist := _surface(GAS, TOXIC_RADIUS * 1.8)
	mist.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mist.position = cloud.position + Vector3.UP * 0.36
	add_child(mist)
	clouds.append({"circle": cloud, "mist": mist, "left": 3.65, "pulse": 0.62})


func _physics_process(delta: float) -> void:
	for i in range(walls.size() - 1, -1, -1):
		var wall: Dictionary = walls[i]
		wall.left -= delta
		if wall.left <= 0:
			wall.body.queue_free()
			walls.remove_at(i)
		elif wall.left < 0.5:
			wall.art.modulate = Color.WHITE * (1.0 + 0.45 * sin(wall.left * 34))
	toxic = false
	for i in range(clouds.size() - 1, -1, -1):
		var cloud: Dictionary = clouds[i]
		cloud.left -= delta
		cloud.pulse -= delta
		if cloud.left <= 0:
			cloud.circle.queue_free()
			cloud.mist.queue_free()
			clouds.remove_at(i)
			continue
		var point: Vector3 = cloud.circle.position
		cloud.mist.position.y = 0.38 + sin(cloud.left * 6.0) * 0.12
		cloud.mist.modulate.a = minf(1, cloud.left * 2)
		var knight: CharacterBody3D = get_parent().knight
		var inside := point.distance_squared_to(knight.position) < TOXIC_RADIUS ** 2 and clear_path(point, knight.position)
		toxic = toxic or inside
		if cloud.pulse <= 0:
			cloud.pulse += 0.75
			if inside and knight.position.y < 0.45:
				knight.take_damage(7)
