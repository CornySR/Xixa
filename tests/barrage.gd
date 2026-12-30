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
	await _heat()
	await _charges()
	await _kill_bonus()
	await _upgrades()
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
		var expected: int = [0, 23, 92, 11, 6][gun]
		_check(absi(shots - expected) <= 1 and reloads == [0, 11, 2, 0, 0][gun], "Sustained fire " + Arsenal.NAMES[gun])
		_check(room.kills == 0 and player.weapon == gun and player.barrage_time == 0, "Stay equipped without kills")
		player.barrage(8)
		reloads = 0
		shots = 0
		_mouse(MOUSE_BUTTON_LEFT, true)
		await _walk([], 420)
		_mouse(MOUSE_BUTTON_LEFT, false)
		if gun in Arsenal.CHARGED:
			_check(reloads == 0 and player.loaded == 0, "Barrage cannot bypass empty energy stores")
			_check(shots in [4, 5] if gun == Weapon.LANCE else shots == 1, "Barrage grants only faster recharge")
		else:
			_check(reloads == 0 and shots > Arsenal.CAPACITY[gun] and player.loaded > 0, "Barrage cycles full magazines")
			_check(player.loaded == Arsenal.CAPACITY[gun] - shots % Arsenal.CAPACITY[gun], "Barrage preserves last-shot cycle")
		room._leave()
		await process_frame


func _heat() -> void:
	var run := Run.new()
	run.slot = Weapon.RIVETER
	await _start(run)
	_aim(PI, 0)
	var guns: Arsenal = player.arsenal
	var cold := guns.spread()
	shots = 0
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 60)
	_check(shots == 12 and is_equal_approx(guns.heat, 0.5), "Twelve shots reach the heat marker")
	_check(is_equal_approx(guns.spread(), cold), "No spread penalty for short bursts")
	await _walk([], 130)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(is_equal_approx(guns.heat, 1.0) and guns.spread() > cold * 8, "Sustained fire widens the shot pattern")
	player.barrage(4)
	player._shoot()
	_check(guns.heat == 1.0 and is_equal_approx(player.cooldown, 0.18), "Barrage keeps hot weapon penalty")
	await _tap(KEY_2)
	await _walk([], 9)
	_check(guns.heat == 1.0, "Switching guns does not reset heat")
	await _walk([], 45)
	_check(guns.heat > 0 and guns.heat < 1, "Cooling starts in the background")
	await _walk([], 80)
	_check(guns.heat == 0 and guns.spread() == cold, "Fully cooled in the background")
	room._leave()
	await process_frame


func _charges() -> void:
	await _start(Run.new())
	var guns: Arsenal = player.arsenal
	var lance := Weapon.LANCE
	var launcher := Weapon.LAUNCHER
	_check(guns.rounds[lance] * Arsenal.SOUL_COST == 100 and guns.rounds[launcher] == 3, "Full stores on entry")
	guns.rounds[lance] = 0
	guns.rounds[launcher] = 0
	guns.tick(player, 1.99)
	_check(guns.rounds[lance] == 0 and guns.rounds[launcher] == 0, "No early shot from fractional energy")
	guns.tick(player, 0.01)
	_check(guns.rounds[lance] == 1, "First lance shot at two seconds")
	guns.tick(player, 2.99)
	_check(guns.rounds[lance] == 2 and guns.rounds[launcher] == 0, "Launcher waits the full five seconds")
	guns.tick(player, 0.01)
	_check(guns.rounds[launcher] == 1, "One ember regenerates in five seconds")
	for gun in Arsenal.CHARGED:
		await _tap(KEY_4 if gun == lance else KEY_5)
		player.loaded = 0
		await _tap(KEY_R)
		_check(player.loaded == 0 and not player.wants_reload and player.reload_time == 0, "No manual refill")
	await _tap(KEY_ESCAPE)
	var partial := guns.recovery.duplicate()
	await _walk([], 30)
	_check(guns.recovery == partial, "Pause freezes background recovery")
	await _tap(KEY_ESCAPE)
	_aim(PI, 0)
	guns.recovery[launcher] = 0.0
	guns.recovery[lance] = 0.0
	player.barrage(8)
	_check(guns.rounds[lance] == 0 and guns.rounds[launcher] == 0, "Barrage cannot refill drained weapons")
	_check(guns.charge_seconds(player, lance) == 1.6 and guns.charge_seconds(player, launcher) == 4.0, "Barrage recharge speed")
	shots = 0
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 238)
	_check(shots == 0 and not player.has_fired, "Holding an empty launcher does not alert the room")
	await _walk([], 5)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(shots == 1 and player.loaded == 0 and guns.rounds[lance] == 2, "Held fire resumes on the first charge")
	room._leave()
	await process_frame


func _kill_bonus() -> void:
	await _start(Run.new())
	var guns: Arsenal = player.arsenal
	var launcher := Weapon.LAUNCHER
	guns.rounds[launcher] = 0
	var foes: Array = room.crypt.get_node("Enemies").get_children()
	player.effects.strike(foes[0], 1, Vector3.ZERO)
	_check(guns.recovery[launcher] == 0, "No bonus for a hit")
	player.effects.strike(foes[0], 999, Vector3.ZERO)
	_check(is_equal_approx(guns.recovery[launcher], 0.2), "Direct kill advances ember by one second")
	player.effects.strike(foes[1], 999, Vector3.ZERO, false, true)
	foes[2].wound(999, Vector3.ZERO)
	_check(is_equal_approx(guns.recovery[launcher], 0.2), "No bonus on blast or indirect kill")
	guns.recovery[launcher] = 0.9
	player.effects.strike(foes[3], 999, Vector3.ZERO)
	_check(guns.rounds[launcher] == 1 and is_equal_approx(guns.recovery[launcher], 0.15),
			"Fourth kill triggers barrage and carries partial recovery over")
	guns.recover(player, launcher, 30)
	_check(guns.rounds[launcher] == 3 and guns.recovery[launcher] == 0, "No stockpiling at capacity")
	room._leave()
	await process_frame


func _upgrades() -> void:
	await _start(Run.new())
	var guns: Arsenal = player.arsenal
	var lance := Weapon.LANCE
	var book: Arsenal.Armory = player.armory
	var magazine := Arsenal.Armory.Slot.MAGAZINE
	book.collect("drum", 2)
	book.install(lance, magazine, "drum")
	player.refresh_mods()
	_check(Arsenal.capacity(lance, book.builds[lance]) == 6 and guns.rounds[lance] == 4, "Larger cell starts unfilled")
	guns.recover(player, lance, 3.0)
	_check(guns.rounds[lance] == 5 and guns.recovery[lance] == 0.5, "Larger cell accepts extra energy")
	book.collect("clip", 3)
	book.install(lance, magazine, "clip")
	player.refresh_mods()
	_check(guns.rounds[lance] == 4 and guns.recovery[lance] == 0, "Remove excess energy on capacity change")
	_check(is_equal_approx(guns.charge_seconds(player, lance), 1.5), "Quick clip speeds up recovery")
	player.character.chosen.append("reload")
	_check(is_equal_approx(guns.charge_seconds(player, lance), 1.2), "Reload talent and clip stack")
	player.character.chosen.erase("reload")
	book.install(lance, magazine, "")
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
	for layout in Run.AREAS.size():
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
		_check(group.size() == (48 if layout in Run.LARGE else [23, 23, 17, 23][layout]), "Dense formation in " + Run.AREAS[layout])
		_aim(PI, 0)
		player._shoot()
		await _walk([], 3)
		var awake := func(foe): return foe.active
		_check(group.filter(awake).size() == 2, "First shot alerts a pair")
		await _walk([], 120)
		var pressure := 7 if layout in Run.LARGE else 5
		_check(group.filter(awake).size() == pressure, "Alert in bounded groups in " + Run.AREAS[layout])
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
	_check(player.loaded == 4 and room.total == 48, "Legacy checkpoint loads with full soul energy and new groups")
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
