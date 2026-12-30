extends Node3D

const Run := preload("res://scripts/crypt/run.gd")
const Dungeons := preload("res://scripts/crypt/dungeons.gd")
const FROST := preload("res://assets/crypt/frost.png")
const SHARDS := preload("res://assets/crypt/shards.png")
const FOG := [Color("123445"), Color("173859"), Color("481125"), Color("351837"),
	Color("143632"), Color("461f20"), Color("201944"), Color("561125"), Color("22412c"), Color("243757")]
const FIRES := [Color("ff863a"), Color("63ccff"), Color("ff4232"), Color("e575ff"),
	Color("abff60"), Color("ff7636"), Color("b072ff"), Color("ff5930"), Color("caff35"), Color("5bdaff")]
const ACCENTS := [Color("32e7d4"), Color("728aff"), Color("ff6032"), Color("ff9238"),
	Color("20efa7"), Color("ff8742"), Color("56ccff"), Color("ff3a59"), Color("8dfa45"), Color("69b8ff")]
const STONE := preload("res://assets/crypt/masonry.png")
const FLOOR := preload("res://assets/crypt/slate.png")
const TRIM := preload("res://assets/crypt/gilt.png")
const BANNER := preload("res://assets/crypt/banner.png")
const PORTAL := preload("res://assets/crypt/portal.png")
const FIRE := preload("res://assets/world/flame.png")
const SKULL := preload("res://assets/crypt/skull.png")
const GLOW := preload("res://assets/world/glow.png")
const BARS := preload("res://assets/crypt/bars.png")
const CHAIN := preload("res://assets/crypt/chain.png")
const BLOOD := preload("res://assets/crypt/blood.png")
var dungeon: Dungeons
var exit_point := Vector3(0, 0, -13.1)

var paths := AStarGrid2D.new()
var portal: Sprite3D
var exit_light: OmniLight3D
var fires: Array[Sprite3D] = []
var torch_lights: Array[OmniLight3D] = []
var flicker := 0.0
var layout := Run.Layout.CRYPT
var keeper := -1
var palette := Run.Layout.CRYPT
var materials := {}


func _ready() -> void:
	palette = Run.LARGE[keeper] if keeper >= 3 else layout
	if layout >= Run.Layout.GARDEN:
		dungeon = Dungeons.new(layout - Run.Layout.GARDEN)
		var extent := dungeon.half * Dungeons.SIZE * 2
		paths.region = Rect2i(-extent, extent * 2 + Vector2i.ONE)
	else:
		paths.region = Rect2i(-15, -27, 31, 51)
	paths.cell_size = Vector2(0.5, 0.5)
	paths.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	paths.update()
	_environment()
	if dungeon:
		dungeon.build(self)
		return
	_shell()
	var span: float = [3.6, 2.4, 4.7, 4.3][layout]
	for z in [5, -6 if layout == Run.Layout.CRYPT else -5]:
		for side in [-1, 1]:
			_column(span * side, z)
			_torch(Vector3(span * side, 2.15, z + 0.78), z == 5)
			if z == 5:
				$Remains.impact(Vector3(span * side, 2.4, z + 0.78), Vector3.UP)
		_arch(span, z)
	_partition()
	for side in [-1, 1]:
		_hanging(side * 3, -13.93, 0)
		_hanging(side * 3, 11.93, PI)
		if layout != Run.Layout.CRYPT:
			for z in [-11.5, -6.8, -1.5, 4.4, 9.8]:
				var art := FROST if layout == Run.Layout.CLOISTER else SHARDS
				var cluster := _sprite(art, Vector3(side * 7.61, 0.98, z), 0.02)
				cluster.rotation.y = -side * 1.12
				cluster.flip_h = side < 0
				cluster.shaded = false
	_gate()
	_light(Vector3(0, 3.2, 9.5), Color("447c9f"), 1.8, 7)
	var accent: Color = ACCENTS[layout]
	if keeper >= 0:
		accent = ACCENTS[palette] if keeper >= 3 else [Color("64dc94"), Color("ff632d"), Color("aa7aff")][keeper]
		for side in [-1, 1]:
			var emblem := _sprite(Dungeons.ORNAMENTS[keeper], Vector3(side * 5.5, 3.3, -13.91), 0.026)
			emblem.shaded = false
	_light(Vector3(0, 3.1, -4.5), accent, 3.0, 8)
	_light(Vector3(0, 2.8, 1.8), accent, 2.9, 6)
	for spot in [Vector3(-1.3, 0.015, 7.3), Vector3(3.9, 0.015, 4.1),
			Vector3(-1.2, 0.015, -2.0), Vector3(-3.2, 0.015, -8.6)]:
		var puddle := _sprite(BLOOD, spot, 0.019)
		puddle.rotation.x = -PI / 2
		puddle.rotate_object_local(Vector3.BACK, spot.z)
		puddle.shaded = false
		puddle.modulate = Color("993f50")


func _partition() -> void:
	if layout == Run.Layout.FORK:
		_block(Vector3(0, 2.5, 0), Vector3(5.6, 5, 0.85), STONE, true)
		_hanging(0, 0.47, 0)
		_hanging(0, -0.47, PI)
	for side in [-1, 1]:
		if layout == Run.Layout.CRYPT:
			_block(Vector3(side * 5.4, 2.5, 0), Vector3(5.2, 5, 0.85), STONE, true)
			_hanging(side * 5.55, 0.47, 0)
			_hanging(side * 5.55, -0.47, PI)
		if layout == Run.Layout.ARENA:
			_column(side * 6.2, 0)
			_torch(Vector3(side * 6.2, 2.15, 0.86))
		else:
			_column(side * 2.88, 0)
			_torch(Vector3(side * 3, 2.15, 0.86))
			_torch(Vector3(side * 3, 2.15, -0.86))
	if layout != Run.Layout.ARENA:
		_arch(2.88, 0)


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("101321")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8999bd")
	env.ambient_light_energy = 0.23
	env.fog_enabled = true
	env.fog_light_color = FOG[palette]
	env.fog_density = 0.025 if dungeon else 0.051
	if dungeon:
		env.ambient_light_energy = 0.48
	var settings := WorldEnvironment.new()
	settings.environment = env
	add_child(settings)


func _shell() -> void:
	var floor_art: Texture2D = Dungeons.FLOORS[keeper - 3] if keeper >= 3 else FLOOR
	var stone: Texture2D = Dungeons.WALLS[keeper] if keeper >= 3 else STONE
	_block(Vector3(0, -0.25, -1), Vector3(16, 0.5, 26), floor_art, true)
	_block(Vector3(0, 5.25, -1), Vector3(16, 0.5, 26), STONE, true)
	for z in [-14.25, 12.25]:
		_block(Vector3(0, 2.5, z), Vector3(16, 5, 0.5), stone, true)
	for side in [-1, 1]:
		_block(Vector3(side * 8.25, 2.5, -1), Vector3(0.5, 5, 26), stone, true)
		for height in [0.19, 4.12]:
			_block(Vector3(side * 7.92, height, -1), Vector3(0.2, 0.36, 26), TRIM)
		for z in [-11, -3, 3, 9]:
			_block(Vector3(side * 7.94, 2.5, z), Vector3(0.4, 5, 0.84))
			_torch(Vector3(side * 7.44, 2.15, z))
		for z in [-7, 6]:
			_hanging(side * 7.93, z, -side * PI / 2)
		for z in [-12.4, -5, 0, 4.7, 10.5]:
			var grate := _sprite(BARS, Vector3(side * 7.93, 1.5, z), 0.022)
			grate.rotation.y = -side * PI / 2
		for z in [-10, -5, 0, 5, 10]:
			_block(Vector3(side * 1.75, 0.002, z - 0.5), Vector3(0.12, 0.005, 5), TRIM)


func _column(x: float, z: float) -> void:
	_block(Vector3(x, 2.5, z), Vector3(1.02, 5, 1.02), STONE, true)
	for y in [0.23, 3.65, 4.76]:
		_block(Vector3(x, y, z), Vector3(1.38, 0.46, 1.38))
		_block(Vector3(x, y + 0.11, z), Vector3(1.41, 0.09, 1.41), TRIM)
	for y in [0.63, 3.28]:
		_block(Vector3(x, y, z), Vector3(1.13, 0.18, 1.13), TRIM)


func _arch(x: float, z: float) -> void:
	_block(Vector3(0, 4.8, z), Vector3(2 * x, 0.4, 0.98))
	for side in [-1, 1]:
		for offset in [1.2, 1.65]:
			var chain := _sprite(CHAIN, Vector3(side * (x - offset), 4.15, z + 0.58),
					0.016 if offset == 1.2 else 0.012)
			chain.rotation.z = side * 0.08
		for step in 5:
			var width := 0.68 + step * 0.43
			_block(Vector3(side * (x - width / 2), 3.47 + step * 0.26, z),
					Vector3(width, 0.27, 0.97))
		var hanger := _sprite(SKULL, Vector3(side * (x - 0.4), 3.69, z + 0.7), 0.019)
		hanger.rotation.y = -side * 0.25


func _gate() -> void:
	for side in [-1, 1]:
		_column(exit_point.x + side * 1.6, exit_point.z - 0.45)
		_torch(exit_point + Vector3(side * 1.6, 2.1, 0.37))
	_block(exit_point + Vector3(0, 3.83, -0.4), Vector3(3.2, 0.8, 0.95), TRIM)
	portal = _sprite(PORTAL, exit_point + Vector3.UP * 1.65, 0.036)
	portal.shaded = false
	portal.modulate = Color("85323f")
	exit_light = _light(exit_point + Vector3(0, 1.5, 1), Color("b62432"), 1.7, 5)


func open_gate() -> void:
	portal.modulate = Color.WHITE
	exit_light.light_color = Color("2cffdc")
	exit_light.light_energy = 5


func _hanging(x: float, z: float, angle: float) -> void:
	var flag := _sprite(BANNER, Vector3(x, 2.98, z), 0.028)
	flag.rotation.y = angle


func _torch(point: Vector3, shadows := false) -> void:
	_block(point - Vector3.UP * 0.38, Vector3(0.14, 0.62, 0.14), TRIM)
	_block(point - Vector3.UP * 0.16, Vector3(0.29, 0.16, 0.29), TRIM)
	var fire := _sprite(FIRE, point + Vector3.UP * 0.12, 0.032)
	fire.hframes = 6
	fire.frame = fires.size() % 6
	fire.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	fire.shaded = false
	if palette == Run.Layout.MARSH:
		fire.modulate = Color(0.53, 1.8, 0.22)
	elif palette in [Run.Layout.CLOISTER, Run.Layout.FORTRESS]:
		fire.modulate = Color(0.35, 1.4, 3.0)
	var halo := _sprite(GLOW, point + Vector3.UP * 0.18, 0.016)
	halo.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	halo.modulate = Color(FIRES[palette], 0.54)
	halo.shaded = false
	fires.append(fire)
	var light := _light(point + Vector3.UP * 0.24, FIRES[palette], 4.0, 3.95)
	light.shadow_enabled = shadows
	torch_lights.append(light)


func _light(point: Vector3, tint: Color, energy: float, radius: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = point
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = radius
	add_child(light)
	return light


func _physics_process(delta: float) -> void:
	flicker -= delta
	if flicker <= 0.0:
		flicker = 0.1
		for light in torch_lights:
			light.light_energy = randf_range(3.65, 4.28)
		for fire in fires:
			fire.frame = (fire.frame + 1) % fire.hframes


func _sprite(texture: Texture2D, point: Vector3, pixel_size: float) -> Sprite3D:
	var art := Sprite3D.new()
	art.position = point
	art.texture = texture
	art.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	art.pixel_size = pixel_size
	art.shaded = true
	art.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(art)
	return art


func _material(texture: Texture2D) -> StandardMaterial3D:
	if materials.has(texture):
		return materials[texture]
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * (0.85 if texture == TRIM else 0.37)
	material.roughness = 0.9
	materials[texture] = material
	return material


func _block(point: Vector3, size: Vector3, texture := STONE, solid := false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(texture)
	var surface := MeshInstance3D.new()
	surface.position = point
	surface.mesh = mesh
	add_child(surface)
	if not solid:
		return
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	surface.add_child(body)
	if point.y > 0 and point.y < 4:
		# Use the same walls for collision and pathfinding.
		var area := Rect2(Vector2(point.x, point.z) - Vector2(size.x, size.z) / 2,
				Vector2(size.x, size.z)).grow(0.36)
		var start := Vector2i((area.position * 2).ceil()).max(paths.region.position)
		var end := Vector2i((area.end * 2).ceil()).min(paths.region.end)
		for row in range(start.y, end.y):
			for col in range(start.x, end.x):
				var cell := Vector2i(col, row)
				paths.set_point_solid(cell)
