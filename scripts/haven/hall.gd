extends Node3D

const Stations := preload("res://scripts/haven/stations.gd")
const Place := Stations.Place
const STONE := preload("res://assets/crypt/masonry.png")
const FLOOR := preload("res://assets/crypt/slate.png")
const TRIM := preload("res://assets/crypt/gilt.png")
const FIRE := preload("res://assets/world/flame.png")
const GLOW := preload("res://assets/world/glow.png")
const BANNER := preload("res://assets/crypt/banner.png")
const PORTAL := preload("res://assets/crypt/portal.png")
const GOLD := Color("bd8240")
const BRASS := Color("67412f")
const WOOD := Color("592c29")
const IRON := Color("252438")
const EMBER := Color("ff9c43")
const AQUA := Color("35f2e7")
static var glass: Texture2D
var batches := {}
var relics: Array[Sprite3D] = []
var flames: Array[Sprite3D] = []
var lights: Array[OmniLight3D] = []
var portal: Sprite3D
var clock := 0.0
var frame := 0


func build(awards: Array) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0d0e25")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("acb8ed")
	env.ambient_light_energy = 0.52
	env.fog_enabled = true
	env.fog_light_color = Color("25234b")
	env.fog_density = 0.023
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	if not glass:
		glass = _window()
	_shell()
	_gate()
	for i in range(1, Stations.SPOTS.size()):
		_station(i, awards)
	_submit()


# Shared cube meshes keep the fine inlays, arches and furniture in a few draw calls.
func _box(center: Vector3, dimensions: Vector3, finish: Variant, yaw := 0.0, roll := 0.0) -> void:
	if not batches.has(finish):
		batches[finish] = []
	var rotation_basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll)
	batches[finish].append(Transform3D(rotation_basis * Basis.from_scale(dimensions), center))


func _submit() -> void:
	for finish in batches:
		var material := StandardMaterial3D.new()
		if finish is Texture2D:
			material.albedo_texture = finish
			material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
			material.uv1_triplanar = true
			material.uv1_world_triplanar = true
			material.uv1_scale = Vector3.ONE * (0.85 if finish == TRIM else 0.37)
		else:
			material.albedo_color = finish
			if finish == AQUA or finish == EMBER:
				material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var mesh := BoxMesh.new()
		mesh.material = material
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = batches[finish].size()
		for n in multi.instance_count:
			multi.set_instance_transform(n, batches[finish][n])
		var surface := MultiMeshInstance3D.new()
		surface.multimesh = multi
		surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(surface)
	batches.clear()


func _solid(center: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = dimensions
	body.position = center
	body.add_child(shape)
	add_child(body)


func _art(texture: Texture2D, point: Vector3, pixel: float, yaw := 0.0) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.position = point
	sprite.rotation.y = yaw
	sprite.pixel_size = pixel
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	return sprite


func _light(point: Vector3, color: Color, strength: float, radius: float) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = point
	lamp.light_color = color
	lamp.light_energy = strength
	lamp.omni_range = radius
	add_child(lamp)
	return lamp


func _torch(point: Vector3) -> void:
	_box(point - Vector3.UP * 0.35, Vector3(0.13, 0.55, 0.13), BRASS)
	_box(point - Vector3.UP * 0.12, Vector3(0.33, 0.18, 0.33), TRIM)
	var fire := _art(FIRE, point + Vector3.UP * 0.24, 0.034)
	fire.hframes = 6
	fire.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	flames.append(fire)
	var halo := _art(GLOW, point + Vector3.UP * 0.27, 0.018)
	halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	halo.modulate = Color(EMBER, 0.42)
	lights.append(_light(point + Vector3.UP * 0.22, Color("ff9249"), 3.8, 5.2))


func _shell() -> void:
	_box(Vector3(0, -0.25, 0), Vector3(16, 0.5, 20), FLOOR)
	_solid(Vector3(0, -0.25, 0), Vector3(16, 0.5, 20))
	_box(Vector3(0, 8.25, 0), Vector3(16, 0.5, 20), STONE)
	_box(Vector3(0, 0.004, 0.4), Vector3(3.35, 0.008, 17.8), Color("681b36"))
	for side in [-1, 1]:
		var north := Vector3(0, 4, side * 10.25)
		var west := Vector3(side * 8.25, 4, 0)
		_box(north, Vector3(17, 8, 0.5), STONE)
		_solid(north, Vector3(17, 8, 0.5))
		_box(west, Vector3(0.5, 8, 20), STONE)
		_solid(west, Vector3(0.5, 8, 20))
		for y in [0.25, 3.35, 7.6]:
			_box(Vector3(side * 7.9, y, 0), Vector3(0.23, 0.31, 20), TRIM)
			_box(Vector3(0, y, side * 9.9), Vector3(16, 0.31, 0.23), TRIM)
		for edge in [1.32, 1.55, 3.95]:
			_box(Vector3(side * edge, 0.012, 0), Vector3(0.065, 0.012, 19.9), GOLD)
		for z in range(-8, 10):
			_box(Vector3(side * 1.44, 0.02, z), Vector3(0.18, 0.01, 0.18), GOLD, PI / 4)
		for z in [-5, 0, 5]:
			_art(glass, Vector3(side * 7.92, 5.55, z), 0.033, -side * PI / 2)
		for z in [-9.94, 9.94]:
			var angle := 0.0 if z < 0 else PI
			_art(glass, Vector3(side * 4.65, 4.5, z), 0.056, angle)
			_art(BANNER, Vector3(side * 6.85, 4.46, z), 0.041, angle)
			_light(Vector3(side * 4.65, 4.3, z * 0.91), Color("4986ff"), 4.8, 6)
		for z in [-7.5, -2.5, 2.5, 7.5]:
			var x: float = side * 4.85
			_box(Vector3(x, 4, z), Vector3(0.72, 8, 0.72), STONE)
			_solid(Vector3(x, 4, z), Vector3(0.88, 8, 0.88))
			for y in [0.2, 0.61, 3.76, 4.15, 7.6]:
				_box(Vector3(x, y, z), Vector3(0.98, 0.3, 0.98), TRIM)
			_torch(Vector3(x - side * 0.59, 2.26, z))
			_arch_half(Vector3(0, 3.9, z), side, 4.85, 3.9, 0.7)
			_box(Vector3(side * 6.4, 4.16, z), Vector3(3.1, 0.45, 0.68), STONE)
			_box(Vector3(x, 5.4, z), Vector3(0.68, 0.36, 5.0), TRIM)
	_light(Vector3(0, 5, 0), Color("8c9ffd"), 3.8, 8.8)
	for n in 16:
		var angle := n * TAU / 16.0
		_box(Vector3(0, 0.02, 2.4).rotated(Vector3.UP, angle), Vector3(0.96, 0.02, 0.09), GOLD, angle)
	var seal := _art(preload("res://assets/crypt/warning.png"), Vector3(0, 0.045, 0), 0.034)
	seal.rotation.x = -PI / 2
	seal.modulate = Color("e49d5b")


func _arch_half(foot: Vector3, side: int, width: float, height: float, depth: float) -> void:
	var prev := foot + Vector3(side * width, 0, 0)
	for n in range(1, 10):
		var angle := n * PI / 18.0
		var point := foot + Vector3(side * width * cos(angle), height * sin(angle), 0)
		var center := (prev + point) * 0.5
		var roll := atan2(point.y - prev.y, point.x - prev.x)
		_box(center, Vector3(point.distance_to(prev) + 0.1, 0.52, depth), STONE, 0, roll)
		_box(center + Vector3.BACK * depth * 0.5, Vector3(point.distance_to(prev) + 0.05, 0.12, 0.06), GOLD, 0, roll)
		prev = point


func _gate() -> void:
	var gate: Vector3 = Stations.SPOTS[Place.GATE]
	_solid(gate, Vector3(4.5, 4, 0.95))
	for side in [-1, 1]:
		_box(gate + Vector3(side * 2.05, 1.5, 0), Vector3(0.63, 3, 0.8), STONE)
		for y in [0.24, 1.15, 2.75]:
			_box(gate + Vector3(side * 2.05, y, 0), Vector3(0.8, 0.29, 1), TRIM)
		_arch_half(gate + Vector3.UP * 2.93, side, 2.05, 2.45, 0.8)
		_art(BANNER, gate + Vector3(side * 2.97, 3.75, -0.4), 0.032)
		_torch(gate + Vector3(side * 2.05, 1.93, 0.57))
	portal = _art(PORTAL, gate + Vector3.UP * 2.24, 0.056)
	_art(preload("res://assets/ui/crest.png"), gate + Vector3(0, 5.34, 0.5), 0.026)
	_light(gate + Vector3(0, 2, 1.3), AQUA, 6.4, 6)
	for i in 3:
		_box(gate + Vector3(0, 0.09 - i * 0.03, i * 0.4), Vector3(4.72 + i * 0.5, 0.12, 0.56), TRIM)


func _station(i: int, awards: Array) -> void:
	var center: Vector3 = Stations.SPOTS[i]
	var yaw := -signf(center.x) * PI / 2 if center.x else PI
	var front := Vector3.BACK.rotated(Vector3.UP, yaw)
	var right := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	var size := Vector3(1.95, 1.42, 3.35) if center.x else Vector3(5, 1.5, 1.48)
	_solid(center + Vector3.UP * 0.71, size)
	var length := 3.2 if center.x else 5.0
	_box(center + Vector3.UP * 0.44, Vector3(length, 0.88, 1.4), WOOD, yaw)
	for y in [0.14, 0.9]:
		_box(center + Vector3.UP * y, Vector3(length + 0.08, 0.15, 1.51), TRIM, yaw)
	for x in [-1.4, 0, 1.4]:
		_box(center + Vector3.UP * 0.5 + right * x, Vector3(0.1, 0.84, 1.47), BRASS, yaw)
	var mark := center + front * 0.61 + Vector3.UP * 2.85
	_box(mark, Vector3(1.15, 1.15, 0.09), GOLD, yaw, PI / 4)
	_box(mark + front * 0.055, Vector3(1.06, 1.06, 0.06), IRON, yaw, PI / 4)
	_art(Stations.icon(i), mark + front * 0.105, 0.063, yaw)
	for edge in [-0.38, 0.38]:
		_art(preload("res://assets/crypt/chain.png"), mark + right * edge + Vector3.UP * 1.04, 0.013, yaw)
	_light(center + front * 1.28 + Vector3.UP * 1.65, Stations.TINT[i], 2.6, 4.7)
	var top := center + Vector3.UP
	match i:
		Place.FORGE:
			_art(preload("res://assets/crypt/furnace.png"), top + Vector3.UP * 1.18 - front, 0.023, yaw)
			_box(top + Vector3.UP * 0.2, Vector3(0.65, 0.45, 0.55), IRON, yaw)
			_box(top + Vector3.UP * 0.55, Vector3(1.46, 0.27, 0.65), IRON, yaw)
			_box(top + Vector3.UP * 0.75, Vector3(0.93, 0.14, 0.22), EMBER, yaw)
			_torch(top + right * 1.1 + Vector3.UP * 0.34)
		Place.LAB:
			for n in 7:
				var p := top + right * (n - 3) * 0.39 + front * (0.3 if n % 2 else -0.2)
				var bottle := _art(preload("res://assets/crypt/tonic.png"), p + Vector3.UP * 0.27, 0.017, yaw)
				bottle.modulate = [Color.WHITE, Color(0.4, 2, 4), Color(0.8, 3, 1)][n % 3]
		Place.MARKET:
			_art(Stations.trader(), center + Vector3.UP * 1.14 - front * 0.86, 0.068, yaw)
			for n in 6:
				_box(top + right * (n - 3) * 0.34, Vector3(0.26, 0.07 + 0.13 * (n % 3), 0.24), GOLD, yaw)
		Place.CHEST:
			_box(top + Vector3.UP * 0.41, Vector3(1.88, 0.82, 0.91), BRASS, yaw)
			_box(top + Vector3.UP * 0.53, Vector3(1.92, 0.07, 0.95), AQUA, yaw)
			for dx in [-0.73, 0, 0.73]:
				_box(top + Vector3.UP * 0.42 + right * dx, Vector3(0.17, 0.88, 0.98), GOLD, yaw)
		Place.ARMORY:
			_art(preload("res://assets/crypt/riveter.png"), top + Vector3.UP * 0.65, 0.008, yaw)
			for side in [-1, 1]:
				_art(preload("res://assets/crypt/shells.png"), top + right * side + Vector3.UP * 0.25, 0.017, yaw)
		Place.BOOK:
			_art(preload("res://assets/crypt/library.png"), top + Vector3.UP * 1.15 - front, 0.029, yaw)
			for side in [-1, 1]:
				_box(top + Vector3.UP * 0.14 + right * side * 0.34, Vector3(0.7, 0.16, 0.9), Color("edca8d"), yaw, side * 0.21)
			_art(preload("res://assets/crypt/skull.png"), top + right * 1.19 + Vector3.UP * 0.24, 0.014, yaw)
		Place.TROPHIES:
			var spacing := length / awards.size()
			for n in awards.size():
				var p := top + right * ((n + 0.5) * spacing - length * 0.5)
				_box(p + Vector3.UP * 0.12, Vector3(spacing * 0.86, 0.25, 0.66), TRIM, yaw)
				var cup := _art(Stations.award(n), p + Vector3.UP * 0.67, spacing * 0.062, yaw)
				relics.append(cup)
				if not awards[n]:
					cup.modulate = Color("3e3a58")


func _process(delta: float) -> void:
	clock += delta
	portal.rotation.z = sin(clock * 0.85) * 0.09
	portal.scale = Vector3.ONE * (1.0 + 0.027 * sin(clock * 2.1))
	for i in relics.size():
		relics[i].position.y = 1.72 + sin(clock * 1.75 + i) * 0.045
	if frame != int(clock * 10):
		frame = int(clock * 10)
		for i in flames.size():
			flames[i].frame = (frame + i) % 6
			lights[i].light_energy = 3.5 + 0.38 * sin(clock * 8.4 + i)


static func _window() -> Texture2D:
	var image := Image.create(58, 112, false, Image.FORMAT_RGBA8)
	var panes := [Color("142858"), Color("2959a7"), Color("2286b5"), Color("508dda"), Color("354585")]
	for y in 112:
		for x in 58:
			var dx := absf(x - 28.5)
			var rim := maxf(dx, Vector2(dx + 13, maxf(0, 42 - y)).length() - 13)
			if rim > 28:
				continue
			var radius := Vector2(dx, y - 45).length()
			var color: Color = panes[(int((x + y) / 14.0) + int((x - y + 112) / 14.0) * 3) % 5]
			if (x + y) % 14 == 0 or (112 + x - y) % 14 == 0 or int(dx) == 10:
				color = Color("151735")
			if radius < 20:
				color = Color("102359")
				if absf(radius - 15) < 1 or absf(radius - 19) < 1:
					color = Color("f5b768")
				if dx * 1.8 + absf(y - 45) < 17 or dx + absf(y - 45) * 2 < 16:
					color = Color("71eafa") if radius < 6 else Color("fff4b1")
			if rim > 25 or y >= 109:
				color = Color("d39457") if rim < 27 else Color("241932")
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)
