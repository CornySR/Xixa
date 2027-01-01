extends "res://tests/descent.gd"

const Run := preload("res://scripts/crypt/run.gd")

func _run() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	main.checkpoint.path = "user://test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	main.profile.path = ""
	root.add_child(main)
	await process_frame
	_test_generation()
	await _test_portal()
	if failures:
		quit(1)
		return
	await _test_save()
	await _test_equipment()
	await _test_layouts()
	await _test_attacks()
	await _test_elites()
	await _test_curses()
	# Let the asynchronous dummy audio driver release the final damage clip.
	OS.delay_msec(80)
	for frame in 8:
		await process_frame
	print("Depths: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_generation() -> void:
	var run := Run.new()
	var layouts := {}
	var patterns := {}
	var curses := {}
	var valid := true
	for sample in 1000:
		run.world_seed = sample
		run.depth = 1 + sample % 120
		var foes := run.lineup()
		var layout := run.layout(run.depth)
		var choices := run.offers()
		var curse := run.curse(run.depth)
		layouts[layout] = true
		curses[curse] = true
		if run.depth % 3 == 0:
			patterns[run.boss_type()] = true
		valid = valid and (foes.size() == 48 if layout in Run.LARGE else (foes.size() >= 12 and foes.size() <= 23)) and foes == run.lineup()
		valid = valid and (foes.filter(func(id): return id in Run.Bosses.IDS).size() == (1 if run.depth % 3 == 0 else 0))
		valid = valid and choices.size() == 3 and choices == run.offers()
		for choice in choices:
			valid = valid and choices.count(choice) == 1
	_check(valid, "1,000 runs should have stable choices, bounded parties and a boss every third floor")
	_check(layouts.size() == 10 and curses.size() == 5 and patterns.size() == 6, "All floor variants should occur")
	for id in Run.BLESSINGS:
		if Run.BLESSINGS[id][2] > 0:
			run.ranks[id] = Run.BLESSINGS[id][2]
	_check(run.offers().size() == 3 and "ward" in run.offers(), "Maxed ranks must still offer three blessings")


func _test_portal() -> void:
	var run := Run.new()
	run.world_seed = 20
	main._start_descent(run)
	_bind_room()
	await _walk([], 4)
	await _play_through()
	_check(room.blessings.visible and room.blessings.get_child_count() == 3, "Portal offers three choices")
	var picked := run.offers()[1]
	var carried: int = player.health
	await _tap(KEY_2)
	_bind_room()
	_check(not paused and room.run.depth == 2 and room.kills == 0, "Number key enters second floor")
	_check(room.run.slain == 16 and room.crypt.layout == Run.Layout.CLOISTER, "Keep kills and switch layout")
	_check(player.weapon == player.Weapon.AXE and player.health >= carried, "Carry weapon and heal")
	if Run.BLESSINGS[picked][2] > 0:
		_check(run.rank(picked) == 1, "Carry selected rank")
	await _walk([], 4)
	await _tap(KEY_2)
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fight(true)
	_mouse(MOUSE_BUTTON_LEFT, false)
	print("Second floor: ", room.kills, " of ", room.total, ", HP ", player.health)
	_check(room.kills == room.total, "Second floor should be beatable through normal input")
	if room.kills != room.total:
		for enemy in room.crypt.get_node("Enemies").get_children():
			print(player.position, " -> ", enemy.kind, " ", enemy.position)
		return
	await _go_to(room.crypt.exit_point)
	_check(room.blessings.visible, "Frost corridor leads to portal")
	await _click(room.blessings.get_child(0))
	_bind_room()
	_check(room.run.depth == 3 and room.hud.boss.kind == "regent" and not paused, "Click enters boss room")


func _test_save() -> void:
	var entry_hp: int = room.run.life
	var entry_seed: int = room.run.world_seed
	player.take_damage(7)
	await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Save"))
	var checkpoint = main.checkpoint
	_check(checkpoint.exists(), "Explicit save creates a checkpoint")
	await _click(room.actions.get_node("Menu"))
	var button: Button = main.menu.get_node("Options/Continue")
	_check(button.visible and not button.disabled, "Valid checkpoint enables continue")
	if not button.visible or button.disabled:
		quit(1)
		return
	await _click(button)
	_bind_room()
	_check(room.run.depth == 3 and player.health == entry_hp, "Load entrance, not mid-combat state")
	_check(room.run.world_seed == entry_seed and room.run.slain == 34, "Resume seed and score")
	await _walk([], 4)
	await _go_to(Vector3(-6, 0, 6))
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fight(true)
	_mouse(MOUSE_BUTTON_LEFT, false)
	print("Boss floor: ", room.kills, " of ", room.total, ", HP ", player.health)
	_check(room.kills == room.total, "Defeat the blood regent and escort after loading")
	if room.kills == room.total:
		_check(main.profile.armory.grades.get("breath", -1) >= 4, "First regent rewards the legendary shotgun")
		await _go_to(room.crypt.exit_point)
		_check(room.blessings.visible, "Boss portal offers blessings")
		await _tap(KEY_ENTER)
		_bind_room()
		_check(room.run.depth == 4 and not paused, "Enter continues beyond the first boss")
	else:
		for enemy in room.crypt.get_node("Enemies").get_children():
			print(player.position, " -> ", enemy.kind, " ", enemy.position)
	var content := FileAccess.get_file_as_string(checkpoint.path)
	if not room.finished:
		await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Retry"))
	_bind_room()
	_check(room.run.depth == 1 and room.run.ranks.is_empty(), "Retry resets progression")
	await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Save"))
	_check(room.confirming and FileAccess.get_file_as_string(checkpoint.path) == content, "Require confirmation")
	await _click(room.actions.get_node("Save"))
	_check(checkpoint.read().depth == 1, "Confirmed replacement writes the new run")
	var bad: Dictionary = JSON.parse_string(content)
	for pair in [["version", 6], ["life", -2], ["slot", 1.5], ["ranks", {"edge": 999}], ["cache", "yes"]]:
		var broken := bad.duplicate(true)
		broken[pair[0]] = pair[1]
		_check(not checkpoint._decode(JSON.stringify(broken)), "Reject invalid " + pair[0])
	var file := FileAccess.open(checkpoint.path, FileAccess.WRITE)
	file.store_string("{")
	file.close()
	_check(not checkpoint.read() and checkpoint.save(room.run, true) != OK, "Protect a broken checkpoint")
	_check(FileAccess.get_file_as_string(checkpoint.path) == "{", "Broken data must remain unchanged")
	room._leave()
	await process_frame
	_check(button.disabled, "Invalid checkpoint disables continue")
	DirAccess.remove_absolute(checkpoint.path)


func _test_equipment() -> void:
	var run := Run.new()
	run.ranks = {"shot": 1, "edge": 2, "leech": 1, "loader": 2, "armor": 1, "heart": 2, "stride": 1}
	main._start_descent(run)
	_bind_room()
	_check(player.max_health == 150 and player.axe_damage == 72 and player.pellet_damage == 12, "Stack damage and life")
	_check(is_equal_approx(player.reload_duration, 0.46) and player.speed_factor > 1, "Stack reload and speed")
	player.take_damage(12)
	_check(player.health == 90, "Armor reduces incoming damage")
	room.crypt.get_node("Enemies").get_child(0).wound(999, Vector3.FORWARD, true)
	_check(player.health == 93, "Melee kills grant life")
	await _tap(KEY_1)
	await _walk([], 13)
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 3)
	_mouse(MOUSE_BUTTON_LEFT, false)
	await _tap(KEY_2)
	await _walk([], 12)
	_check(player.weapon == player.Weapon.SHOTGUN, "Buffer weapon switch during an axe swing")
	await _walk([], 12)
	player._shoot()
	await _tap(KEY_R)
	await _walk([], 30)
	_check(player.reload_time > 0, "Buffer reload during recoil")
	player.loaded = 0
	await _walk([], 45)
	_check(player.weapon == player.Weapon.SHOTGUN and player.loaded == 2, "Stay with selected gun")
	player.loaded = 0
	await _walk([], 32)
	_check(player.weapon == player.Weapon.SHOTGUN and player.loaded == 2, "Reload automatically when empty")
	room._leave()
	await process_frame


func _test_layouts() -> void:
	for level in [13, 14, 15, 16, 17, 19, 20]:
		var run := Run.new()
		run.world_seed = 20
		run.depth = level
		main._start_descent(run)
		_bind_room()
		var grid: AStarGrid2D = room.crypt.paths
		var gate: Vector3 = room.crypt.exit_point
		var goal := Vector2i((Vector2(gate.x, gate.z) * 2).round())
		var locations: Array = room.crypt.get_node("Enemies").get_children() + room.supplies + [player]
		for item in locations:
			var start := Vector2i((Vector2(item.position.x, item.position.z) * 2).round())
			_check(not grid.get_id_path(start, goal).is_empty(), "Unreachable spawn %s in %d" % [start, level])
		for enemy in room.crypt.get_node("Enemies").get_children():
			enemy.wound(1000, Vector3.FORWARD)
		for enemy in room.crypt.get_node("Enemies").get_children():
			if enemy.summoned:
				enemy.wound(1000, Vector3.FORWARD)
		await process_frame
		if room.director:
			_check(not room.hazards.cleared and room.director.reserve > 0, "Portal waits for reinforcements")
			# Fast-forward only the intervals between waves, resolving real spawns and kills.
			for step in 90:
				if room.hazards.cleared:
					break
				room.director.tick(4.0)
				for enemy in room.crypt.get_node("Enemies").get_children():
					enemy.wound(1000, Vector3.FORWARD)
				await process_frame
		var remains: Node3D = room.crypt.get_node("Remains")
		_check(remains.fragments.size() == 42 and remains.marks.size() <= 96, "Limit debris and blood")
		_check(room.hazards.cleared and room.hazards.bolts.is_empty(), "Clear hazards on last kill")
		room._leave()
		await process_frame


func _test_attacks() -> void:
	for level in [3, 6, 9]:
		var run := Run.new()
		run.depth = level
		run.ward = true
		main._start_descent(run)
		_bind_room()
		await _walk([], 4)
		var boss: CharacterBody3D = room.hud.boss
		_check(boss.windup > 0, "Boss should telegraph from the start")
		await _walk([], 55)
		if level == 9:
			_check(boss.rush > 0, "Ash regent charges")
		else:
			_check(room.hazards.bolts.size() >= (16 if level == 6 else 5), "Fan and ring attacks")
		room._leave()
		await process_frame
	var run := Run.new()
	run.depth = 2
	main._start_descent(run)
	_bind_room()
	var enemies := {}
	for enemy in room.crypt.get_node("Enemies").get_children():
		enemies[enemy.kind] = enemy
		enemy.set_physics_process(false)
	var hound: CharacterBody3D = enemies.hound
	hound.position = Vector3(0, 0, 6.5)
	hound.set_physics_process(true)
	await _walk([], 32)
	_check(hound.rush > 0, "Hound lunges after a wind-up")
	await _walk([], 24)
	_check(player.health == 89, "Hound deals damage once")
	hound.set_physics_process(false)
	enemies.oracle.position = Vector3(-1, 0, 8)
	hound.wound(30, Vector3.FORWARD)
	var remaining: int = hound.health
	_check(enemies.oracle._heal() and hound.health == remaining + 24, "Oracle heals a wounded ally")
	await _walk([], 40)
	var crusher: CharacterBody3D = enemies.crusher
	crusher.position = Vector3(0, 0, 8.3)
	crusher.set_physics_process(true)
	await _walk([], 48)
	_check(crusher.slam.visible and room.hud.danger, "Crushing blow is marked")
	await _walk([KEY_SPACE], 14)
	_check(not crusher.slam.visible and player.health == 89, "Jump over a crushing blow")
	crusher.set_physics_process(false)
	await _walk([], 48)
	var hazards: Node3D = room.hazards
	hazards.burst(Vector3(0, 0.87, 8), Vector3.BACK, 1, 0, 5)
	await _walk([], 26)
	_check(player.health == 81 and hazards.bolts.is_empty(), "Moving bolt hits the player")
	hazards.burst(Vector3(2.4, 0.87, 4), Vector3.BACK, 100, 0, 5)
	_check(hazards.bolts.size() == 96, "Bound projectile count")
	await _walk([], 20)
	_check(hazards.bolts.is_empty(), "Pillar absorbs projectiles")
	room._leave()
	await process_frame


func _test_curses() -> void:
	var run := Run.new()
	run.world_seed = 20
	for level in range(4, 8):
		run.depth = level
		main._start_descent(run)
		_bind_room()
		var guard: CharacterBody3D
		for enemy in room.crypt.get_node("Enemies").get_children():
			enemy.set_physics_process(false)
			if enemy.kind == "guard":
				guard = enemy
		match run.curse(level):
			Run.Curse.SHARDS:
				guard.wound(1000, Vector3.FORWARD)
				_check(room.hazards.bolts.size() == 6, "Shards on death")
			Run.Curse.SIGILS:
				await _walk([], 217)
				_check(room.hazards.sigil != null and room.hud.danger, "Mark danger before damage")
				await _walk([], 70)
				_check(player.health == 84, "Staying on the rune deals damage")
			Run.Curse.HASTE:
				_check(guard.speed > 2.2, "Haste increases speed")
			Run.Curse.FRENZY:
				_check(guard.rest < 0.5, "Frenzy shortens recovery")
		room._leave()
		await process_frame


func _test_elites() -> void:
	var run := Run.new()
	run.world_seed = 20
	run.depth = 8
	run.ward = true
	main._start_descent(run)
	_bind_room()
	var enemies := {}
	for enemy in room.crypt.get_node("Enemies").get_children():
		enemy.set_physics_process(false)
		enemies[enemy.kind] = enemy
	var shield: CharacterBody3D = enemies.bastion
	shield.wound(40, Vector3.FORWARD)
	_check(shield.health == shield.max_health - 10, "Shield blocks 75 percent of pellets")
	shield.wound(20, Vector3.FORWARD, true)
	shield.wound(40, Vector3.FORWARD)
	_check(shield.health == shield.max_health - 70, "Axe opens shield for the next shot")
	var harpy: CharacterBody3D = enemies.harpy
	harpy.position = Vector3(0, 0, 6)
	harpy.set_physics_process(true)
	await _walk([], 52)
	_check(room.hazards.bolts.size() == 7 and absf(harpy.position.x) > 0.1, "Harpy shoots and strafes")
	room._leave()
	await process_frame
	for choice in ["ward", "cache", "feast"]:
		run = Run.new()
		run.depth = 12
		for id in Run.BLESSINGS:
			if Run.BLESSINGS[id][2] > 0:
				run.ranks[id] = Run.BLESSINGS[id][2]
		main._start_descent(run)
		_bind_room()
		run.advance(choice, player, room.total)
		match choice:
			"ward":
				_check(run.curse(13) == 0 and run.curse(14) != 0, "Ward lasts for one floor")
			"cache":
				_check(run.cache, "Cache primes the next floor for continuous fire")
			"feast":
				_check(run.life == 200, "Feast restores upgraded maximum")
		room._leave()
		await process_frame
