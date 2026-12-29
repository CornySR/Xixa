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
]
const WALLS := [
	preload("res://assets/crypt/garden.png"), preload("res://assets/crypt/foundry.png"),
	preload("res://assets/crypt/vault.png"),
]
const CAPS := preload("res://assets/crypt/caps.png")
const MOSS := preload("res://assets/crypt/moss.png")
const FURNACE := preload("res://assets/crypt/furnace.png")
const LIBRARY := preload("res://assets/crypt/library.png")
const ORNAMENTS := [
	preload("res://assets/crypt/garden_crest.png"), preload("res://assets/crypt/foundry_crest.png"),
	preload("res://assets/crypt/vault_crest.png"),
]

var rows: Array
var theme: int
var map_texture: ImageTexture
var start: Vector3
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
	arena._block(Vector3.DOWN * 0.25, size, arena.FLOOR, true)
	arena._block(Vector3.UP * 5.25, size, WALLS[theme], true)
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
				arena._block(center + Vector3.UP * 2.5, Vector3((end - x) * SIZE, 5, SIZE), WALLS[theme], true)
				for y in [0.2, 4.5]:
					arena._block(center + Vector3.UP * y, Vector3((end - x) * SIZE + 0.09, 0.25, SIZE + 0.09), arena.TRIM)
				x = end
				continue
			match tile:
				"S": start = point
				"E": arena.exit_point = point + Vector3.FORWARD * 1.15
				"x": enemies.append(point)
				"+": tonics.append(point + Vector3.UP * 0.34)
				"a": crates.append(point + Vector3.UP * 0.34)
				"O":
					arena._column(point.x, point.z)
					arena._torch(point + Vector3(0, 2.1, 0.84))
					arena.torch_lights.back().omni_range = 7.5
			for axis in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if rows[z + axis.y][x + axis.x] == "#":
					_decorate(arena, point, axis, (x + z + axis.x) % 2 == 0)
			if theme == 1 and (x + z) % 2 == 1:
				arena._block(point + Vector3.UP * 4.78, Vector3(4, 0.43, 0.48), arena.TRIM)
			x += 1
	# All three positions fit inside each marked 4 m cell. Alternate the third
	# member between packs so the entry and the far wings both get trios.
	var anchors := enemies.size()
	var trios := Run.LARGE_COUNT - 2 * anchors
	for i in anchors:
		var side := 1.0 if i % 2 == 0 else -1.0
		enemies.append(enemies[i] + Vector3(1.25 * side, 0, 0.9))
		if i % 2 == 0 and trios > 0:
			enemies.append(enemies[i] + Vector3(-1.25, 0, -0.9))
			trios -= 1
	arena.get_node("Knight").position = start + Vector3.UP * 0.01
	arena.get_node("Knight/Eyes").far = 85.0
	arena._light(start + Vector3.UP * 3, arena.ACCENTS[arena.layout], 3.2, 9.0)
	for z in [-17, 0, 17]:
		for x in [-12, 12]:
			arena._light(Vector3(x, 3.5, z), arena.ACCENTS[arena.layout], 3.3, 12.0)
	arena._gate()


func _decorate(arena: Node3D, point: Vector3, axis: Vector2i, crest: bool) -> void:
	var normal := Vector3(-axis.x, 0, -axis.y)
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
