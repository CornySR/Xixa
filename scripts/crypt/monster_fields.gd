extends Node3D

# Effects that outlive the caster share the room's pause and portal cleanup.
signal summoned(kind: String, point: Vector3)

const WALL := preload("res://assets/crypt/bonewall.png")
const GAS := preload("res://assets/crypt/bile.png")
const SIGIL := preload("res://assets/crypt/warning.png")
const TOXIC_RADIUS := 1.75
const MAX_SUMMONS := 6
const WALL_SIZE := Vector3(2.48, 1.7, 0.24)

var corpses: Array[Dictionary] = []
var clouds: Array[Dictionary] = []
var walls: Array[Dictionary] = []
var living := 0
var toxic := false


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
	if foe.summoned or foe.elite or foe.kind in ["regent", "colossus", "necromancer", "bomber"]:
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
			return true
	return false


func raise_wall(point: Vector3, aim: Vector3) -> bool:
	if walls.size() >= 3:
		return false
	var box := BoxShape3D.new()
	box.size = WALL_SIZE
	var facing := Basis.looking_at(aim, Vector3.UP)
	var center := Vector3(point.x, 0.88, point.z)
	var at := Transform3D(facing, center)
	if not _vacant(box, at):
		return false
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = box
	wall.add_child(shape)
	var art := _surface(WALL, WALL_SIZE.x)
	art.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	wall.add_child(art)
	wall.transform = at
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
