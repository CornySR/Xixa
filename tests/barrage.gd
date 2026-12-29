extends "res://tests/descent.gd"

const Run := preload("res://scripts/crypt/run.gd")
const Arsenal := Run.Arsenal
const Weapon := Arsenal.Weapon

var shots := 0
var reloads := 0


func _run() -> void:
	main = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	main.profile.path = ""
	main.checkpoint.path = ""
	root.add_child(main)
	await process_frame
	await _continuous_fire()
	await _streaks()
	await _volleys()
	await _formations()
	await _saves()
	OS.delay_msec(100)
	print("Barrage: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _start(run: Run) -> void:
	main._start_descent(run)
	_bind_room()
	for enemy in room.crypt.get_node("Enemies").get_children():
		enemy.set_physics_process(false)
	player.sound_requested.connect(_count)
	await _walk([], 4)


func _count(clip: AudioStream) -> void:
	if clip == player.RATTLE:
		reloads += 1
	elif clip in Arsenal.SOUNDS:
		shots += 1


func _continuous_fire() -> void:
	# Face a wall and hold fire well beyond the old starting reserves.
	for gun in range(1, 5):
		var run := Run.new()
		run.slot = gun
		await _start(run)
		_aim(PI, 0)
		shots = 0
		reloads = 0
		_mouse(MOUSE_BUTTON_LEFT, true)
		await _walk([], 960)
		_mouse(MOUSE_BUTTON_LEFT, false)
		print(Arsenal.NAMES[gun], " / 16 s: ", shots, " shots, ", reloads, " reloads")
		_check(shots > [0, 12, 72, 12, 9][gun] and reloads >= 3, "Sustained fire " + Arsenal.NAMES[gun])
		_check(room.kills == 0 and player.weapon == gun and player.barrage_time == 0, "Stay equipped without kills")
		player.barrage(8)
		reloads = 0
		shots = 0
		_mouse(MOUSE_BUTTON_LEFT, true)
		await _walk([], 420)
		_mouse(MOUSE_BUTTON_LEFT, false)
		_check(reloads == 0 and shots > Arsenal.CAPACITY[gun] and player.loaded > 0, "Barrage cycles full magazines")
		_check(player.loaded == Arsenal.CAPACITY[gun] - shots % Arsenal.CAPACITY[gun], "Barrage preserves last-shot cycle")
		room._leave()
		await process_frame


func _streaks() -> void:
	await _start(Run.new())
	var enemies: Array = room.crypt.get_node("Enemies").get_children()
	for i in 3:
		enemies[i].wound(999, Vector3.ZERO)
	_check(player.streak == 3 and player.barrage_time == 0, "Build streak without triggering early")
	await _walk([], 155)
	_check(player.streak == 0, "Streak times out")
	player.loaded = 0
	await _walk([], 3)
	_check(player.reload_time > 0, "Empty magazine triggers a reload")
	for i in range(3, 7):
		enemies[i].wound(999, Vector3.ZERO)
	_check(player.barrage_time == 4 and player.loaded == 2 and player.reload_time == 0, "Four fast kills finish the reload")
	await _tap(KEY_3)
	await _tap(KEY_ESCAPE)
	var frozen: float = player.barrage_time
	var window: float = player.streak_time
	var piece: RigidBody3D = room.crypt.get_node("Remains").fragments.back()
	var point := piece.position
	await _walk([], 60)
	_check(player.barrage_time == frozen and player.streak_time == window and frozen > 3, "Pause freezes both clocks")
	_check(piece.position == point, "Fresh debris stays still during pause")
	await _tap(KEY_ESCAPE)
	await _walk([], 14)
	_check(not piece.freeze and piece.position.y > point.y, "Debris keeps its upward impulse after pause")
	player.loaded = 1
	await _tap(KEY_R)
	_check(player.reload_time == 0 and not player.wants_reload, "R cannot interrupt barrage")
	player._shoot()
	_check(player.loaded == 36 and player.barrage_time > 0, "Barrage follows weapon switch")
	for i in range(7, 11):
		enemies[i].wound(999, Vector3.ZERO)
	_check(player.streak == 8 and player.barrage_time > 7, "Eight consecutive kills extend barrage")
	await _walk([], 490)
	_check(player.barrage_time == 0 and player.streak == 0, "Return to regular fire")
	player.loaded = 1
	player._shoot()
	await _walk([], 9)
	_check(player.reload_time > 0, "Reload resumes after barrage")
	room._leave()
	await process_frame


func _volleys() -> void:
	await _start(Run.new())
	var hazards: Node3D = room.hazards
	var enemy: CharacterBody3D = room.crypt.get_node("Enemies").get_child(6)
	enemy.aim = Vector3.BACK
	enemy._attack(10)
	_check(hazards.bolts.size() == 3 and hazards.velocities[1].x == 0, "Cantor starts with an aimed fan")
	enemy._attack(10)
	_check(hazards.bolts.size() == 7 and hazards.velocities[4].x * hazards.velocities[5].x < 0, "Open lane on second volley")
	await _walk([], 360)
	_check(hazards.bolts.is_empty() and hazards.idle.size() == 7, "Recycle spent projectiles")
	var point := Vector3(0, 1, 11)
	hazards.burst(point, Vector3.BACK, 7, 0.1, 5, false, true)
	_check(hazards.idle.is_empty() and hazards.sticky.count(true) == 7, "Reuse ordinary bolts as web shots")
	await _walk([], 20)
	hazards.burst(point, Vector3.BACK, 7, 0.1, 5)
	_check(hazards.bolts.size() == 7 and not hazards.sticky.has(true) and not hazards.bounces.has(1), "Reset pooled shot properties")
	_check(hazards.bolts.all(func(bolt): return bolt.visible and bolt.modulate == Color.WHITE and bolt.texture == hazards.BOLT),
			"Restore normal visuals")
	hazards.stop()
	hazards.burst(point, Vector3.BACK, 4, 0.1, 5)
	await process_frame
	_check(hazards.get_child_count() == 0 and hazards.idle.is_empty() and hazards.bolts.is_empty(), "No lingering shots at the portal")
	room._leave()
	await process_frame


func _formations() -> void:
	for layout in 7:
		var run := Run.new()
		run.depth = 15 if layout == Run.Layout.ARENA else 16
		run.world_seed = 0
		while run.layout(run.depth) != layout:
			run.world_seed += 1
		await _start(run)
		var group: Array = room.crypt.get_node("Enemies").get_children()
		var clear := true
		var grid: AStarGrid2D = room.crypt.paths
		var start := Vector2i((Vector2(player.position.x, player.position.z) * 2).round())
		for i in group.size():
			var point: Vector3 = group[i].position
			var cell := Vector2i((Vector2(point.x, point.z) * 2).round())
			clear = clear and point.distance_to(player.position) > 4 and not grid.get_id_path(start, cell).is_empty()
			for j in i:
				clear = clear and point.distance_to(group[j].position) > 0.8
			group[i].active = false
		_check(clear, "Reachable, separated spawns in " + Run.AREAS[layout])
		_check(group.size() == [23, 23, 17, 23, 48, 48, 48][layout], "Dense formation in " + Run.AREAS[layout])
		_aim(PI, 0)
		player._shoot()
		await _walk([], 3)
		var awake := func(foe): return foe.active
		_check(group.filter(awake).size() == 2, "First shot alerts a pair")
		await _walk([], 120)
		var pressure := 7 if layout in Run.LARGE else 5
		_check(group.filter(awake).size() == pressure, "Alert in bounded groups")
		for i in group.size() - pressure:
			group[i].wound(9999, Vector3.ZERO, true)
		await _walk([], 40)
		_check(room.crypt.get_node("Enemies").get_children().all(awake), "Last enemies join the fight")
		room._leave()
		await process_frame


func _saves() -> void:
	var checkpoint = main.checkpoint
	var data := {"version":2, "life":85, "seed":20, "depth":2, "slain":19, "slot":3,
			"entry":4, "stock":[48, 8, 6], "ammo":10, "ranks":{}, "ward":false}
	var old: Run = checkpoint._decode(JSON.stringify(data))
	_check(old and old.slot == Weapon.LANCE and old.slain == 19 and not old.cache, "Read format 2")
	for pair in [["stock", [48, -1, 6]], ["ammo", "12"], ["ammo", 99], ["slain", 48]]:
		var bad := data.duplicate(true)
		bad[pair[0]] = pair[1]
		_check(not checkpoint._decode(JSON.stringify(bad)), "Keep old validation for " + pair[0])
	await _start(old)
	_check(player.loaded == 6 and room.total == 48, "Legacy checkpoint loads with fresh magazines and new groups")
	room._leave()
	await process_frame
	data.erase("ammo")
	data.erase("stock")
	data.version = 3
	data.cache = true
	var upgraded: Run = checkpoint._decode(JSON.stringify(data))
	await _start(upgraded)
	_check(player.barrage_time > 14.8 and player.barrage_time <= 15, "Saved blessing grants 15 seconds at entry")
	var other: String = upgraded.offers().filter(func(id): return id != "cache")[0]
	upgraded.advance(other, player, room.total)
	_check(not upgraded.cache, "No carry-over of active barrage")
	room._leave()
	await process_frame
