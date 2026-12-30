extends "res://tests/traverse.gd"

const Keystones := preload("res://scripts/progression/keystones.gd")
const Profile := preload("res://scripts/progression/profile.gd")
const Elite := preload("res://scripts/crypt/elite.gd")


func _run() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	var path := "user://abyss-test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	main.profile.path = path + ".json"
	main.checkpoint.path = path + "-checkpoint.json"
	root.add_child(main)
	await process_frame
	_ladders()
	_imports_and_chests()
	await _timed_run()
	for route in range(1, Run.LARGE.size()):
		if failures == 0:
			await _untimed_run(route)
	if failures == 0:
		await _mechanics()
	if is_instance_valid(room):
		room._leave()
	await process_frame
	OS.delay_msec(100)
	for file in [main.profile.path, main.checkpoint.path]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	print("Abyss: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _timed_run() -> void:
	var ui = main.key_menu
	await _tap(KEY_K)
	_check(ui.visible and not ui.timed and ui.level == 1, "Start with an optional clock")
	await _click(ui.routes[1])
	_check(ui.preview.entry == Run.Layout.FOUNDRY and ui.higher.disabled, "Route and locked levels")
	await _tap(KEY_ESCAPE)
	_check(not ui.visible and main.menu.get_node("Options/Keys").has_focus(), "Return focus to keys")
	await _click(main.menu.get_node("Options/Keys"))
	ui.world_seed = 20
	await _click(ui.timer)
	await _click(ui.save)
	_check(main.profile.autosave, "Opt in from keys")
	var expected: Array = ui.preview.modifiers.duplicate()
	await _click(ui.start)
	_bind_room()
	await _walk([], 4)
	_check(room.run.timed and room.run.modifiers == expected and room.hud.elite_count == 2, "Play the preview")
	var normal := Run.new()
	_check(main.checkpoint.save(normal) == OK, "Set unrelated checkpoint")
	_check(main.checkpoint.save(room.run, true) == ERR_UNAVAILABLE, "Cannot overwrite normal checkpoint")
	for key in [KEY_ESCAPE, KEY_T, KEY_I]:
		await _tap(key)
		var time: float = room.run.elapsed
		if key == KEY_ESCAPE:
			_check(not room.actions.get_node("Save").visible, "Checkpoint action hidden")
		await _walk([], 6)
		_check(paused and time == room.run.elapsed, "Stop the clock in panels")
		await _tap(KEY_ESCAPE)
		_check(not paused, "Return to play")
	await _clear_rooms(KEY_3)
	_check(room.won and paused and room.prize != "", "Victory from real input awards loot")
	if not room.won:
		return
	var xp: int = main.profile.character.xp
	room._finish_key()
	_check(main.profile.character.xp == xp, "Only one reward per run")
	var copy := Profile.new()
	copy.path = main.profile.path
	copy.open()
	_check(copy.keys.available(0) == 4 and copy.keys.records[0][0] == room.run.time_ms(), "Saved time bonus and record")
	_check(copy.keys.seal(0) == 1 and copy.armory.grades.has(room.prize), "Saved seal and chest")
	await _tap(KEY_ENTER)
	_check(ui.visible and ui.level == 4 and ui.preview.life == 105, "Return to improved key")
	await _retry_and_continue(ui, normal)


func _untimed_run(route: int) -> void:
	var ui = main.key_menu
	await _tap(KEY_K)
	ui.world_seed = 20
	await _click(ui.routes[route])
	if ui.timed:
		await _click(ui.timer)
	await _click(ui.start)
	_bind_room()
	await _walk([], 4)
	await _clear_rooms([KEY_3, KEY_4, KEY_5][route % 3])
	_check(room.won and main.profile.keys.available(route) == 2, "Untimed clear using normal controls")
	if not room.finished:
		room._show_overlay("Abort", true)
	await _tap(KEY_ESCAPE)
	_check(ui.visible and ui.route == route, "Return to selected dungeon")
	await _tap(KEY_K)


func _clear_rooms(gun: Key) -> void:
	await _tap(gun)
	await _navigate()
	print(Run.AREAS[room.run.entry], " +1: ", room.kills, "/", room.total, ", HP ", player.health, ", portal ", room.blessings.visible)
	_check(room.kills == 48 and room.blessings.visible and room.hud.elite_count == 0, "Clear dungeon with normal controls")
	if not room.blessings.visible:
		return
	var before: float = room.run.elapsed
	var expected: Array = room.run.modifiers.duplicate()
	await _walk([], 8)
	_check(room.run.elapsed == before, "Clock paused during blessings")
	await _tap(KEY_1)
	_bind_room()
	await _walk([], 4)
	_check(room.run.depth == 2 and room.run.modifiers == expected, "Arena retains modifiers")
	_check(room.run.elapsed > before if room.run.timed else room.run.elapsed == 0, "Arena retains clock setting")
	await _tap(KEY_5)
	await _go_to(Vector3(-6, 0, 6))
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fight(true)
	_mouse(MOUSE_BUTTON_LEFT, false)
	if room.kills == room.total:
		await _go_to(room.crypt.exit_point)
	print("Arena +1: ", room.kills, "/", room.total, ", HP ", player.health, ", time ", room.run.time_ms())


func _retry_and_continue(ui: Control, normal: Run) -> void:
	await _click(ui.lower)
	_check(ui.level == 3, "Replay lower levels")
	await _click(ui.higher)
	_check(ui.level == 4 and ui.preview.modifiers.size() == 2, "Higher key adds second modifier")
	await _click(ui.start)
	_bind_room()
	await _walk([], 6)
	var expected: Array = room.run.modifiers.duplicate()
	player.take_damage(10000)
	await process_frame
	await process_frame
	_check(paused and not room.won and main.profile.keys.available(0) == 4, "Death preserves key")
	await _click(room.actions.get_node("Retry"))
	_bind_room()
	_check(room.run.key_level == 4 and room.run.modifiers == expected and room.kills == 0, "Retry same challenge")
	_check(room.run.elapsed < 0.1 and player.health == 105, "Fresh clock and seal on retry")
	await _tap(KEY_ESCAPE)
	await process_frame
	await _click(room.actions.get_node("Menu"))
	await _tap(KEY_K)
	_check(main.checkpoint.read().world_seed == normal.world_seed, "Checkpoint remains untouched")
	await _click(main.menu.get_node("Options/Continue"))
	_bind_room()
	_check(room.run.route == -1 and player.max_health == 100 and not room.hud.trial, "Continue standard descent without bonuses")
	room._leave()
	await process_frame


func _ladders() -> void:
	var keys := Keystones.new()
	var seen := {}
	_check(not Run.new().start_key(-1, 1, false, keys), "Reject unknown keys")
	_check(not Run.new().start_key(0, 2, false, keys), "Reject locked levels")
	for i in Run.LARGE.size():
		var target: int = Keystones.TARGET_MS[i]
		var fast := floori(target * 0.75)
		_check(Keystones.steps(i, fast) == 3 and Keystones.steps(i, fast + 1) == 2, "Triple threshold")
		_check(Keystones.steps(i, target) == 2 and Keystones.steps(i, target + 1) == 1, "Double threshold")
		_check(keys.available(i) == 1 and keys.seal(i) == 0, "Independent progress")
		_check(keys.complete(i, 1, 0) and keys.available(i) == 2, "Untimed progress")
		_check(keys.complete(i, 1, fast) and keys.available(i) == 4, "Replay for bonus")
		keys.complete(i, 1, 0)
		keys.complete(i, 1, target)
		_check(keys.records[i][0] == fast, "Slower or untimed run keeps record")
		_check(not keys.complete(i, 5, 0), "Cannot skip locked levels")
		for level in range(4, 21):
			var trial := Run.new()
			trial.world_seed = 31 + level
			_check(trial.start_key(i, level, false, keys) and trial.time_ms() == 0, "Replay unlocked tier")
			var count := 2 + int(level >= 8) + int(level >= 12)
			var affixes := trial.modifiers
			var distinct := {}
			for id in affixes:
				distinct[id] = true
				seen[id] = true
			_check(distinct.size() == count and affixes == Run.roll_modifiers(trial.world_seed, i, level), "Stable unique effects")
			_check(trial.layout(1) == Run.LARGE[i] and trial.layout(2) == Run.Layout.ARENA, "Two rooms")
			var foes := trial.lineup()
			var slots := trial.elite_slots(foes)
			_check(slots.size() == 2 + int(level >= 5) + int(level >= 10)
					and slots.keys().all(func(n): return foes[n] not in ["regent", "bomber"]), "Elite distribution")
			keys.complete(i, level, 0)
		_check(keys.available(i) == 20 and keys.seal(i) == 5 and not keys.complete(i, 21, 0), "Level and seal cap")
	_check(seen.size() == 8, "Roll all eight effects")
	var restored := Keystones.new()
	_check(restored.restore(keys.records) and restored.records == keys.records, "Restore skipped levels and max ranks")
	_check(Keystones.precise(146250) == "02:26,25" and Keystones.precise(157500) == "02:37,5", "Exact cutoffs")


func _imports_and_chests() -> void:
	var profile := Profile.new()
	var old := {"version": 1, "xp": 80, "chosen": [], "autosave": false, "souls": 0}
	var legacy := profile._decode(JSON.stringify(old))
	_check(legacy.character.xp == 80 and legacy.keys.available(0) == 1, "Read first version")
	profile.armory.collect("rifling", 2)
	old.version = 2
	old.armory = profile.armory.snapshot()
	legacy = profile._decode(JSON.stringify(old))
	_check(legacy.armory.grades.rifling == 2 and legacy.keys.available(2) == 1, "Read Arsenal profile")
	old.version = 3
	_check(profile._decode(JSON.stringify(old)).is_empty(), "Reject missing records")
	old.records = profile.keys.records.slice(0, 3, 1, true)
	for value in [0, -2, 1.5, 99999999, "0", true]:
		old.records[1][10] = value
		_check(profile._decode(JSON.stringify(old)).is_empty(), "Reject unreachable or malformed times")
	old.records[1].pop_back()
	_check(profile._decode(JSON.stringify(old)).is_empty(), "Reject truncated history")
	var grades := {1: 2, 4: 3, 6: 4, 10: 5, 15: 6}
	for level in grades:
		var book := Profile.Armory.new()
		var prize := book.chest(24, Keystones.prize_grade(level))
		_check(book.grades[prize] == grades[level], "Key chest grade")
	var full := Profile.Armory.new()
	for id in full.MODS:
		full.collect(id, 6 if id in full.UNIQUE else 3)
	_check(full.chest(10, 6).is_empty(), "Never downgrade completed collection")


func _mechanics() -> void:
	for route in 3:
		for level in range(1, 12):
			main.profile.keys.complete(route, level, 0)
	for route in 3:
		var run := Run.new()
		run.world_seed = 20
		run.start_key(route, 12, false, main.profile.keys)
		run.depth = 2
		run.modifiers.assign([Run.Curse.MIRROR, Run.Curse.STORM, Run.Curse.FAMINE, Run.Curse.ECHO])
		main._start_descent(run)
		_bind_room()
		for enemy in room.crypt.get_node("Enemies").get_children():
			enemy.set_physics_process(false)
		await _walk([], 4)
		_check(player.max_health == 115 and is_equal_approx(player.key_critical, 0.06)
				and is_equal_approx(player.reload_duration, 0.70 * 0.88), "All three seal effects")
		_check(is_equal_approx(player.incoming, 1.44) and room.potion == 18, "Level scaling and famine")
		var hazards: Node3D = room.hazards
		var boss: CharacterBody3D = room.hud.boss
		_check(boss.variant == Run.KEEPERS[route] and room.crypt.keeper == route, "Correct keeper")
		if route == 0:
			_test_elites(hazards)
		var hp: int = player.health
		boss.wound(ceili(boss.max_health * 0.35), Vector3.ZERO)
		_check(hazards.phases.size() == 1 and hazards.phases[0].threshold == 2, "First boss phase")
		await _walk([], 60)
		_check(player.health == hp and hazards.bolts.is_empty(), "Warning before damage")
		if route == 0:
			_check(hazards.circles.size() == 3 and hazards.danger(), "Thorn telegraph")
			await _walk([], 30)
			_check(player.health < hp and hazards.circles.is_empty(), "Thorns resolve")
		elif route == 1:
			_check(is_instance_valid(hazards.ring), "Ring telegraph")
			await _walk([], 160)
			_check(player.health < hp and hazards.wave_hit, "Ring damages grounded player")
			await _walk([], 90)
		else:
			await _walk([], 24)
			_check(hazards.bolts.size() == 9 and hazards.bounces[4] == 2, "Reflected fan")
		boss.wound(ceili(boss.max_health * 0.35), Vector3.ZERO)
		_check(hazards.phases.size() == 1 and hazards.phases[0].threshold == 1, "Second boss phase")
		boss.wound(1, Vector3.ZERO)
		_check(hazards.phases.size() == 1, "No repeated phase")
		if route == 1:
			for step in 230:
				if hazards.danger():
					break
				await physics_frame
			hp = player.health
			await _walk([KEY_SPACE], 45)
			_check(not hazards.wave_hit and player.health == hp, "Jump over second wave")
		for enemy in room.crypt.get_node("Enemies").get_children():
			enemy.wound(99999, Vector3.ZERO, true)
			if room.kills == 3:
				_check(not hazards.circles.is_empty(), "Echo leaves a rune")
		_check(hazards.cleared and hazards.phases.is_empty() and hazards.bolts.is_empty()
				and hazards.circles.is_empty() and not hazards.ring, "Clear hazards on last kill")
		player.position = room.crypt.exit_point
		await _walk([], 3)
		_check(room.won and main.profile.keys.records[route][11] == 0 and run.elapsed == 0, "Win without clock")
		room._leave()
		await process_frame
		main._close_keys()


func _test_elites(hazards: Node3D) -> void:
	var roles := {}
	for enemy in room.crypt.get_node("Enemies").get_children():
		if enemy.elite:
			roles[enemy.elite.kind] = enemy
	_check(roles.size() == 3, "All elite roles present")
	var warden: CharacterBody3D = roles[Elite.Kind.WARDEN]
	warden.wound(10, Vector3.ZERO, true)
	_check(warden.max_health - warden.health == 3 and room.hud.elite_target == warden, "Crown guard")
	warden.wound(10, Vector3.ZERO, true)
	_check(warden.max_health - warden.health == 13, "Shield only once")
	var eater: CharacterBody3D = roles[Elite.Kind.DEVOURER]
	eater.health -= 12
	eater.elite.feed(eater.position + Vector3.UP + Vector3.RIGHT * 7)
	_check(eater.health == eater.max_health - 12, "No distant healing")
	eater.elite.feed(eater.position + Vector3.UP * 1.1)
	_check(eater.health == eater.max_health, "Local healing capped at max")
	var storm: CharacterBody3D = roles[Elite.Kind.STORM]
	storm.position = player.position + Vector3.FORWARD * 4
	storm.elite.tick(4.0, 4.0)
	_check(hazards.bolts.size() == 5 and hazards.bounces[0] == 1
			and is_equal_approx(hazards.velocities[0].length(), 6.5), "Storm volley, mirror and wind")
	hazards._physics_process(30.0)
	hazards._physics_process(30.0)
	player.hurt_time = 0.0
