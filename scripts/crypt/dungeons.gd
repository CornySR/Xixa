extends RefCounted

const Run := preload("res://scripts/crypt/run.gd")
# Four metres per cell. # masonry, O lit pillar, x pack, + tonic, a barrage.
# Spawn and gate face along the north-south axis. Each wing has at least two exits.
const SIZE := 4
const MAPS := [
	[
		"###############",
		"#.x..#.E.#..x.#",
		"#.O..x...x..O.#",
		"#+...#...#...a#",
		"##.###.x.###.##",
		"#.x..#...#..x.#",
		"#..O...O...O..#",
		"#....x...x....#",
		"#.##..###..##.#",
		"#.x..x###x..x.#",
		"#..O.......O..#",
		"#a...#..x#...+#",
		"##.###...###.##",
		"#..x.#.x.#.x..#",
		"#..O.......O..#",
		"#.x..a.S.+..x.#",
		"###############",
	],
	[
		"###############",
		"#.E...#..x..+.#",
		"#...x.#.#####.#",
		"###.O.#.#.O.x.#",
		"#.x...#x#...#.#",
		"#.###...#.x.#.#",
		"#.x.#.O.##.##x#",
		"#.O.#..x...#..#",
		"#+..##.###.O.a#",
		"##.x.#.x.#...x#",
		"#..O.#...####.#",
		"#.x..#.O..x...#",
		"#.##.#####.##.#",
		"#..#.x...#x#x.#",
		"#.x#.O.x...O..#",
		"#.a..+...#.S.a#",
		"###############",
	],
	[
		"###############",
		"#..x..#.#..E..#",
		"#.O...x...x.O.#",
		"#.a.#.#x#.#...#",
		"###.#.....#.###",
		"#.x.##.O.##.x.#",
		"#.O.#..x..#.O.#",
		"#...#x...x#..+#",
		"#.x....O....x.#",
		"#+..#x...x#...#",
		"#.O.#..x..#.O.#",
		"#.x.##.O.##.x.#",
		"###.#.....#.###",
		"#...#.#x#.#...#",
		"#.O...x...x.O.#",
		"#..S..#a#..x..#",
		"###############",
	],
	[
		"#################",
		"#...x...E...x...#",
		"#.##..#...#..##.#",
		"#..#..O.x.O..#..#",
		"#.x#.........#x.#",
		"#+...##...##...a#",
		"##.#..O...O..#.##",
		"#..#..#...#..#..#",
		"#.x...#x..#...x.#",
		"#.O..x.....x..O.#",
		"#..x....O....x..#",
		"#....##...##....#",
		"##.####...####.##",
		"#...x.O...O.x...#",
		"#.O.###...###.O.#",
		"#..x..#...#..x..#",
		"###.###.x.###.###",
		"#a....O...O....+#",
		"#...x#.....#x...#",
		"#..+.#a.S..#....#",
		"#################",
	],
	[
		"#####################",
		"#.x...###..x....E...#",
		"#..O....#.O..##...O.#",
		"#....x..#...###..x..#",
		"#.#..##....x..##...+#",
		"#.##.#..O......##.###",
		"#.x..#...##..O..#..x#",
		"#+..##.x..##...x..x.#",
		"#..x.......###..O...#",
		"#.O..##.O...a#...##.#",
		"#...###..x....x..#..#",
		"###..#....O.##..##x.#",
		"#....#.x..###...#...#",
		"#.O.....#....x....Oa#",
		"#..x...##.O..##x....#",
		"#+...#.a..x..##..S..#",
		"#####################",
	],
	[
		"###################",
		"#..E.#....x..#..x.#",
		"#..O....O....#..O.#",
		"#....##...##.x....#",
		"###.###.x.###.###.#",
		"#.x.#.........#a..#",
		"#.O.#.O..x..O.#.x.#",
		"#+..#...###...#..+#",
		"##.x..x.#a#..x..###",
		"#...O...#.#...O...#",
		"###...#.....#..x..#",
		"#..x..###.###.###.#",
		"#.O....x...x..#...#",
		"#...###..O..###.O.#",
		"#.x.#a..###...#.x.#",
		"#...#....x..x.#...#",
		"##.###.O...O.###.##",
		"#...x.+..S........#",
		"###################",
	],
]
const WALLS := [
	preload("res://assets/crypt/garden.png"), preload("res://assets/crypt/foundry.png"),
	preload("res://assets/crypt/vault.png"), preload("res://assets/crypt/cathedral.png"),
	preload("res://assets/crypt/marsh.png"), preload("res://assets/crypt/fortress.png"),
]
const FLOORS := [
	preload("res://assets/crypt/cathedral_floor.png"), preload("res://assets/crypt/marsh_floor.png"),
	preload("res://assets/crypt/fortress_floor.png"),
]
const MURALS := [
	preload("res://assets/crypt/organ.png"), preload("res://assets/crypt/tendrils.png"),
	preload("res://assets/crypt/palisade.png"),
]
const CAPS := preload("res://assets/crypt/caps.png")
const MOSS := preload("res://assets/crypt/moss.png")
const FURNACE := preload("res://assets/crypt/furnace.png")
const LIBRARY := preload("res://assets/crypt/library.png")
const ORNAMENTS := [
	preload("res://assets/crypt/garden_crest.png"), preload("res://assets/crypt/foundry_crest.png"),
	preload("res://assets/crypt/vault_crest.png"), preload("res://assets/crypt/cathedral_crest.png"),
	preload("res://assets/crypt/marsh_crest.png"), preload("res://assets/crypt/fortress_crest.png"),
]

var rows: Array
var theme: int
var map_texture: ImageTexture
var start: Vector3
var clearings: Array[Vector3] = []
var enemies: Array[Vector3] = []
var tonics: Array[Vector3] = []
var crates: Array[Vector3] = []
var half: Vector2i


func _init(index: int) -> void:
	theme = index
	rows = MAPS[index]
	half = Vector2i(rows[0].length() >> 1, rows.size() >> 1)
	# Rasterize the static part of the overhead map only once per floor.
	var image := Image.create(rows[0].length() * 10, rows.size() * 10, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	for z in rows.size():
		for x in rows[z].length():
			if rows[z][x] != "#":
				image.fill_rect(Rect2i(x * 10, z * 10, 10, 10), Color("3b3848"))
			if rows[z][x] == "O":
				image.fill_rect(Rect2i(x * 10 + 3, z * 10 + 3, 4, 4), Color("070916"))
	map_texture = ImageTexture.create_from_image(image)


func _point(x: int, z: int) -> Vector3:
	return Vector3(x - half.x, 0, z - half.y) * SIZE


func build(arena: Node3D) -> void:
	var size := Vector3(rows[0].length() * SIZE, 0.5, rows.size() * SIZE)
	var height := 7.5 if theme == 3 else 5.0
	arena._block(Vector3.DOWN * 0.25, size, FLOORS[theme - 3] if theme >= 3 else arena.FLOOR, true)
	var ceiling: Texture2D = arena.STONE if theme == 5 else WALLS[theme]
	arena._block(Vector3.UP * (height + 0.25), size, ceiling, true)
	for z in rows.size():
		var x := 0
		while x < rows[z].length():
			var point := _point(x, z)
			var tile: String = rows[z][x]
			if tile == "#":
				var end := x + 1
				while end < rows[z].length() and rows[z][end] == "#":
					end += 1
				var center := (point + _point(end - 1, z)) * 0.5
				arena._block(center + Vector3.UP * height * 0.5, Vector3((end - x) * SIZE, height, SIZE), WALLS[theme], true)
				if theme != 4:
					for y in [0.2, height - 0.5]:
						arena._block(center + Vector3.UP * y, Vector3((end - x) * SIZE + 0.09, 0.25, SIZE + 0.09), arena.TRIM)
				x = end
				continue
			if tile in [".", "x", "S"]:
				clearings.append(point)
			match tile:
				"S": start = point
				"E": arena.exit_point = point + Vector3.FORWARD * 1.15
				"x": enemies.append(point)
				"+": tonics.append(point + Vector3.UP * 0.34)
				"a": crates.append(point + Vector3.UP * 0.34)
				"O":
					_pillar(arena, point, height)
			for axis in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if rows[z + axis.y][x + axis.x] == "#":
					_decorate(arena, point, axis, (x + z + axis.x) % 2 == 0)
			if theme == 1 and (x + z) % 2 == 1:
				arena._block(point + Vector3.UP * 4.78, Vector3(4, 0.43, 0.48), arena.TRIM)
			x += 1
	# All three positions fit inside each marked 4 m cell. Alternate the third
	# member between packs so the entry and the far wings both get trios.
	# Slots 19 and 20 belong to the first trio. Place it by the entrance.
	if theme >= 3:
		var nearest := 0
		for i in range(1, enemies.size()):
			if enemies[i].distance_squared_to(start) < enemies[nearest].distance_squared_to(start):
				nearest = i
		var first := enemies[nearest]
		enemies[nearest] = enemies[0]
		enemies[0] = first
	var anchors := enemies.size()
	var trios := Run.LARGE_COUNT - 2 * anchors
	for i in anchors:
		var side := 1.0 if i % 2 == 0 else -1.0
		enemies.append(enemies[i] + Vector3(1.25 * side, 0, 0.9))
		if i % 2 == 0 and trios > 0:
			enemies.append(enemies[i] + Vector3(-1.25, 0, -0.9))
			trios -= 1
	assert(trios == 0 and enemies.size() == Run.LARGE_COUNT)
	arena.get_node("Knight").position = start + Vector3.UP * 0.01
	arena.get_node("Knight/Eyes").far = 105.0
	arena._light(start + Vector3.UP * 3, arena.ACCENTS[arena.layout], 3.2, 9.0)
	for z in [-17, 0, 17]:
		for x in [-12, 12]:
			arena._light(Vector3(x, 3.5, z), arena.ACCENTS[arena.layout], 3.3, 12.0)
	arena._gate()


func _decorate(arena: Node3D, point: Vector3, axis: Vector2i, crest: bool) -> void:
	var normal := Vector3(-axis.x, 0, -axis.y)
	if theme >= 3:
		_regional_art(arena, point, normal, crest)
		return
	if theme == 0 and crest:
		var patch: Sprite3D = arena._sprite(MOSS, point + Vector3.UP * 0.014 - normal * 1.15, 0.033)
		patch.rotation.x = -PI / 2
		var caps: Sprite3D = arena._sprite(CAPS, point + Vector3.UP * 0.69 - normal * 1.78, 0.016)
		caps.rotation.y = atan2(normal.x, normal.z)
		caps.shaded = false
	if not crest:
		if theme == 0 or int(point.x + point.z) % 12 == 0:
			return
		var mural: Sprite3D = arena._sprite(FURNACE if theme == 1 else LIBRARY,
				point + Vector3.UP * 2.3 - normal * 1.91, 0.033)
		mural.rotation.y = atan2(normal.x, normal.z)
		mural.shaded = theme != 1
		return
	var height := 3.45 if theme == 0 else 2.55
	var spot := point + Vector3.UP * height - normal * 1.93
	var art: Sprite3D = arena._sprite(ORNAMENTS[theme], spot, 0.03 if theme != 1 else 0.042)
	art.rotation.y = atan2(normal.x, normal.z)
	art.shaded = theme == 0
	if theme == 2:
		var halo: Sprite3D = arena._sprite(arena.GLOW, spot + normal * 0.05, 0.037)
		halo.rotation.y = art.rotation.y
		halo.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		halo.shaded = false
		halo.modulate = Color(0.52, 0.26, 1, 0.42)


func _pillar(arena: Node3D, point: Vector3, height: float) -> void:
	if theme == 4:
		arena._block(point + Vector3.UP * 2.5, Vector3(1.02, 5, 1.02), WALLS[theme], true)
		arena._block(point + Vector3.UP * 4.6, Vector3(2.4, 0.8, 2.4), WALLS[theme])
		for side in [-1, 1]:
			var vines: Sprite3D = arena._sprite(MURALS[1], point + Vector3(0, 3.27, side * 0.68), 0.024)
			vines.rotation.y = PI if side < 0 else 0.0
	else:
		arena._column(point.x, point.z)
		if theme == 3:
			arena._block(point + Vector3.UP * (height - 1.25), Vector3(1.16, 2.5, 1.16), WALLS[theme])
			for i in 3:
				var span := 1.6 + i * 0.96
				arena._block(point + Vector3.UP * (5.14 + i * 0.9), Vector3(span, 0.82, span), WALLS[theme])
	arena._torch(point + Vector3(0, 2.1, 0.84))
	arena.torch_lights.back().omni_range = 7.5


func _regional_art(arena: Node3D, point: Vector3, normal: Vector3, crest: bool) -> void:
	var index := theme - 3
	var level: float = [3.65, 1.6, 2.55][index] if crest else [2.4, 3.46, 1.55][index]
	var scale: float = [0.039, 0.026, 0.029][index] if crest else [0.036, 0.024, 0.026][index]
	var spot := point + Vector3.UP * level - normal * 1.92
	var art: Sprite3D = arena._sprite(ORNAMENTS[theme] if crest else MURALS[index], spot, scale)
	art.rotation.y = atan2(normal.x, normal.z)
	art.shaded = not crest
	if crest and theme != 5:
		var halo: Sprite3D = arena._sprite(arena.GLOW, spot + normal * 0.08, scale * 1.6)
		halo.rotation.y = art.rotation.y
		halo.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		halo.shaded = false
		halo.modulate = Color(arena.ACCENTS[arena.layout], 0.28)
