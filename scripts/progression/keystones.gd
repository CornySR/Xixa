extends RefCounted

signal changed

const MAX_LEVEL := 20
const TARGET_MS := [180000, 195000, 210000, 210000, 225000, 240000]
const MILESTONES := [1, 5, 10, 15, 20]
const LIFE := 5
const RELOAD := 4
const CRITICAL := 2
const MAX_MS := 86400000
# Per dungeon and level. -1 = unbeaten, 0 = cleared without clock, positive = best ms.
var records := []


func _init() -> void:
	for route in TARGET_MS.size():
		var row := []
		row.resize(MAX_LEVEL)
		row.fill(-1)
		records.append(row)


static func bonus(route: int, rank: int) -> String:
	match route % 3:
		0: return "+%d maximale LP" % (rank * LIFE)
		1: return "%d %% kürzere Nachladezeit" % (rank * RELOAD)
		_: return "+%d %% kritische Trefferchance" % (rank * CRITICAL)


static func precise(ms: int) -> String:
	var fraction := ("%03d" % (ms % 1000)).rstrip("0")
	return clock(ms) + ("," + fraction if fraction else "")


static func clock(ms: int) -> String:
	var seconds := floori(maxi(0, ms) / 1000.0)
	return "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]


static func steps(route: int, ms: int) -> int:
	if ms <= 0 or ms > TARGET_MS[route]:
		return 1
	return 3 if ms * 4 <= TARGET_MS[route] * 3 else 2


static func prize_grade(level: int) -> int:
	if level >= 15:
		return 6
	if level >= 10:
		return 5
	if level >= 6:
		return 4
	return 3 if level >= 4 else 2


func highest(route: int) -> int:
	for i in range(MAX_LEVEL - 1, -1, -1):
		if records[route][i] >= 0:
			return i + 1
	return 0


func available(route: int) -> int:
	var unlocked := 1
	for i in MAX_LEVEL:
		var ms: int = records[route][i]
		if ms >= 0:
			unlocked = maxi(unlocked, i + 1 + steps(route, ms))
	return mini(MAX_LEVEL, unlocked)


func seal(route: int) -> int:
	var best := highest(route)
	var rank := 0
	for level in MILESTONES:
		if level <= best:
			rank += 1
	return rank


# Each column shares one effect. Only the higher rank counts.
func bonus_rank(route: int) -> int:
	return maxi(seal(route % 3), seal(route % 3 + 3))


func complete(route: int, level: int, ms: int) -> bool:
	if route < 0 or route >= records.size() or level < 1 or level > available(route) or ms < 0 or ms > MAX_MS:
		return false
	var old: int = records[route][level - 1]
	if old == -1 or (ms > 0 and (old == 0 or ms < old)):
		records[route][level - 1] = ms
		changed.emit()
	return true


func restore(data: Variant, legacy := false) -> bool:
	if not data is Array or data.size() != (3 if legacy else records.size()):
		return false
	for route in data.size():
		if not data[route] is Array or data[route].size() != MAX_LEVEL:
			return false
		for i in MAX_LEVEL:
			var ms: Variant = data[route][i]
			if not (ms is int or ms is float) or ms != floor(ms) or ms < -1 or ms > MAX_MS:
				return false
			# Replay in ascending order to validate every skip in the ladder.
			if ms >= 0 and not complete(route, i + 1, int(ms)):
				return false
	return true
