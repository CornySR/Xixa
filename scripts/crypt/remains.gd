extends Node3D

const BLOOD := preload("res://assets/crypt/blood.png")
const SKULL := preload("res://assets/crypt/skull.png")
const MAX_FRAGMENTS := 42
const MAX_MARKS := 96
var fragments: Array[RigidBody3D] = []
var marks: Array[Sprite3D] = []
var materials := {}
var particle_meshes := {}
var fragment_meshes := {}
var shapes := {}
var paused_motion := {}


func _notification(what: int) -> void:
	# Opening a menu between physics steps can leave a moving fragment in
	# Godot's pending update list. Let that step finish before restoring motion.
	if what == NOTIFICATION_PAUSED:
		for piece in fragments:
			if piece.sleeping or piece.freeze:
				continue
			paused_motion[piece] = [piece.linear_velocity, piece.angular_velocity]
			piece.freeze = true
		set_physics_process(true)


func _physics_process(_delta: float) -> void:
	if not paused_motion.is_empty():
		get_tree().process_frame.connect(_thaw, CONNECT_ONE_SHOT)
	set_physics_process(false)


func _thaw() -> void:
	if get_tree().paused:
		return
	for piece in fragments:
		if paused_motion.has(piece):
			piece.freeze = false
			piece.linear_velocity = paused_motion[piece][0]
			piece.angular_velocity = paused_motion[piece][1]
	paused_motion.clear()


func _material(color: Color, unlit: bool) -> StandardMaterial3D:
	if not materials.has(color):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = color
		if unlit:
			paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[color] = paint
	return materials[color]


# Show the same bone, skull and blood materials at the entrance before combat starts.
func fallen(point: Vector3) -> void:
	_stain(Vector3(point.x, 0.012, point.z), Vector3.UP, 1.65)
	for i in 4:
		var offset := Vector3(-0.15, 0.15, 0.11) if i == 0 else Vector3(0.13, 0.05, (i - 2) * 0.24)
		var prop := Node3D.new()
		prop.position = point + offset
		prop.rotation.y = i * 1.3
		_decorate(prop, i)
		add_child(prop)


func splatter(origin: Vector3, direction: Vector3, lethal: bool) -> void:
	var size := 1.8 if lethal else 0.72
	_stain(Vector3(origin.x, 0.012, origin.z), Vector3.UP, size)
	for i in (6 if lethal else 2):
		var spray := (direction + Vector3(randf_range(-0.75, 0.75),
				randf_range(-0.95, 0.55), randf_range(-0.75, 0.75))).normalized()
		var query := PhysicsRayQueryParameters3D.create(origin, origin + spray * 4.5, 1)
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if hit and not hit.collider.is_in_group("bone_walls"):
			_stain(hit.position + hit.normal * 0.01, hit.normal, randf_range(0.44, 1.35))
	_scatter(origin, direction, 56 if lethal else 19, Color("a40719"))
	if lethal:
		for i in 7:
			var chunk := _fragment(origin, i)
			chunk.linear_velocity = direction * 2.0 + Vector3(randf_range(-3, 3), randf_range(2, 5), randf_range(-3, 3))
			chunk.angular_velocity = Vector3(randf_range(-7, 7), randf_range(-6, 6), 4.0)


func shatter_shield(point: Vector3, direction: Vector3) -> void:
	_scatter(point, -direction, 23, Color("4cffe8"))
	_scatter(point, -direction, 12, Color("ffbf64"))


func impact(point: Vector3, normal: Vector3) -> void:
	_scatter(point, normal, 9, Color("ffd783"))


func _stain(point: Vector3, normal: Vector3, size: float) -> void:
	var mark := Sprite3D.new()
	mark.texture = BLOOD
	mark.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mark.pixel_size = size / BLOOD.get_width()
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.position = point + normal * randf_range(0.001, 0.004)
	mark.basis = Basis(Quaternion(Vector3.BACK, normal))
	mark.rotate_object_local(Vector3.BACK, randf() * TAU)
	mark.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	add_child(mark)
	marks.append(mark)
	if marks.size() > MAX_MARKS:
		marks.pop_front().queue_free()


func _scatter(point: Vector3, direction: Vector3, count: int, color: Color) -> void:
	var particles := CPUParticles3D.new()
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.position = point
	particles.amount = count
	particles.one_shot = true
	particles.lifetime = 0.46
	particles.explosiveness = 1.0
	particles.direction = (direction + Vector3.UP * 0.6).normalized()
	particles.spread = 85.0
	particles.initial_velocity_min = 1.5
	particles.initial_velocity_max = 5.2
	particles.gravity = Vector3.DOWN * 15
	particles.scale_amount_min = 0.018
	particles.scale_amount_max = 0.085
	if not particle_meshes.has(color):
		var cube := BoxMesh.new()
		cube.material = _material(color, true)
		particle_meshes[color] = cube
	particles.mesh = particle_meshes[color]
	particles.finished.connect(particles.queue_free)
	add_child(particles)
	particles.emitting = true


func _decorate(chunk: Node3D, index: int) -> void:
	if index == 0:
		var head := Sprite3D.new()
		head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head.texture = SKULL
		head.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		head.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		head.pixel_size = 0.013
		chunk.add_child(head)
	else:
		var shard := MeshInstance3D.new()
		shard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var color := Color("e1d3bf") if index % 2 else Color("8c0c18")
		if not fragment_meshes.has(color):
			var bone := BoxMesh.new()
			bone.size = Vector3(0.09, 0.11, 0.28)
			bone.material = _material(color, false)
			fragment_meshes[color] = bone
		shard.mesh = fragment_meshes[color]
		shard.scale.z = randf_range(0.16, 0.4) / 0.28
		chunk.add_child(shard)


func _fragment(point: Vector3, index: int) -> RigidBody3D:
	var chunk := RigidBody3D.new()
	chunk.position = point
	chunk.collision_layer = 0
	chunk.collision_mask = 1
	var collider := CollisionShape3D.new()
	var radius := 0.14 if index == 0 else 0.072
	if not shapes.has(radius):
		var shape := SphereShape3D.new()
		shape.radius = radius
		shapes[radius] = shape
	collider.shape = shapes[radius]
	chunk.add_child(collider)
	_decorate(chunk, index)
	add_child(chunk)
	fragments.append(chunk)
	if fragments.size() > MAX_FRAGMENTS:
		fragments.pop_front().queue_free()
	return chunk


func explosion(point: Vector3) -> void:
	_scatter(point, Vector3.UP, 76, Color("ff8935"))
	var flare := OmniLight3D.new()
	flare.position = point
	flare.light_color = Color("ff783b")
	flare.light_energy = 11
	flare.omni_range = 6
	add_child(flare)
	var tween := flare.create_tween()
	tween.tween_property(flare, "light_energy", 0.0, 0.35)
	tween.tween_callback(flare.queue_free)
