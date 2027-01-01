extends RefCounted

const Run := preload("res://scripts/crypt/run.gd")
const VERSION := 5
const PATH := "user://descent.v1.json"

var path := PATH


func exists() -> bool:
	return FileAccess.file_exists(path)


func save(run: Run, replace := false) -> Error:
	if run.key_level > 0:
		return ERR_UNAVAILABLE
	if exists() and (not replace or not read()):
		return ERR_ALREADY_EXISTS
	var snapshot := {
		"version": VERSION, "legacy_floor": run.legacy_floor, "seed": run.world_seed, "depth": run.depth,
		"life": run.life, "slot": run.slot, "slain": run.slain,
		"entry": run.entry, "cache": run.cache, "ranks": run.ranks, "ward": run.ward,
	}
	var temp := path + ".tmp"
	if FileAccess.file_exists(temp):
		return ERR_ALREADY_IN_USE
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if not file:
		return FileAccess.get_open_error()
	var content := JSON.stringify(snapshot)
	var written := file.store_string(content)
	file.close()
	if not written or FileAccess.get_file_as_string(temp) != content or not _decode(content):
		DirAccess.remove_absolute(temp)
		return ERR_FILE_CORRUPT
	var result := DirAccess.rename_absolute(temp, path)
	if result != OK:
		DirAccess.remove_absolute(temp)
	return result


func read() -> Run:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() > 8192:
		return null
	return _decode(file.get_as_text())


func _decode(text: String) -> Run:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return null
	var data: Dictionary = json.data
	if not data.get("ranks") is Dictionary or not data.get("ward") is bool:
		return null
	for key in ["version", "seed", "depth", "slain", "life", "slot"]:
		if not _integer(data.get(key), 0, 9007199254740991):
			return null
	if int(data.version) not in [1, 2, 3, 4, VERSION] or data.seed > 4294967295 or data.depth < 1:
		return null
	if data.slot > (1 if data.version == 1 else 4):
		return null
	var run := Run.new()
	run.depth = int(data.depth)
	if data.version >= 4 and not data.get("legacy_floor") is bool:
		return null
	run.legacy_floor = data.version < 4 or data.legacy_floor
	if data.version >= 2:
		if not _integer(data.get("entry"), 0, Run.Layout.VAULT if run.legacy_floor else Run.LARGE.back()):
			return null
		if data.entry != Run.Layout.CRYPT and int(data.entry) not in Run.LARGE:
			return null
		run.entry = int(data.entry) as Run.Layout
	if data.version >= 3:
		if not data.get("cache") is bool or (data.cache and (run.depth == 1 or data.ward)):
			return null
		run.cache = data.cache
	elif not _valid_legacy_ammo(data, run.depth):
		return null
	run.world_seed = int(data.seed)
	run.slain = int(data.slain)
	run.life = int(data.life)
	run.slot = int(data.slot)
	run.ward = data.ward
	var spent := 0
	for id in data.ranks:
		if not Run.BLESSINGS.has(id) or not _integer(data.ranks[id], 1, Run.BLESSINGS[id][2]):
			return null
		run.ranks[id] = int(data.ranks[id])
		spent += run.ranks[id]
	if spent >= run.depth or run.life < 1 or run.life > run.max_life():
		return null
	var per_floor := Run.LARGE_COUNT if data.version >= 3 else 19
	if data.version >= 5:
		per_floor += Run.MAX_RESERVE
	if run.slain < 8 * (run.depth - 1) or run.slain > per_floor * (run.depth - 1):
		return null
	if run.ward and run.depth <= 3:
		return null
	return run


func _valid_legacy_ammo(data: Dictionary, depth: int) -> bool:
	# Check old limits before discarding obsolete reserves. A corrupt file must
	# still block replacement, even when the new game no longer uses the values.
	if not _integer(data.get("ammo"), 10, 12 + 34 * (depth - 1)):
		return false
	if data.version == 1:
		return true
	if not data.get("stock") is Array or data.stock.size() != 3:
		return false
	for i in 3:
		var maximum: int = [72, 12, 9][i] + (depth - 1) * [120, 20, 15][i]
		if not _integer(data.stock[i], [48, 8, 6][i], maximum):
			return false
	return true


func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is float or value is int) and value >= low and value <= high and value == floor(value)
