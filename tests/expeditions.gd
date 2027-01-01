extends "res://tests/descent.gd"

const Run := preload("res://scripts/crypt/run.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const Weapon := Arsenal.Weapon

func _run() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	main.checkpoint.path = "user://arsenal-test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	main.profile.path = ""
	root.add_child(main)
	await process_frame
	await _routes()
	await _weapons()
	await _attacks()
	await _checkpoint()
	OS.delay_msec(100)
	print("Expeditions: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _routes() -> void:
	var select: Button = main.menu.get_node("Options/Dungeons")
	await _click(select)
	await _tap(KEY_ESCAPE)
	_check(select.has_focus(), "Escape closes stage picker")
	for i in Run.LARGE.size():
		await _click(select)
		var button: Button = main.menu.get_node("Routes").get_child(i + 1)
		await _click(button)
		_bind_room()
		_check(room.crypt.layout == Run.LARGE[i] and room.run.depth == 1, "Start selected stage directly")
		_check(room.total == 80 and room.hud.arena == room.crypt, "Large dungeon and map initialized")
		var run: Run = room.run
		var route := [run.layout(1), run.layout(2), run.layout(4), run.layout(5), run.layout(7), run.layout(8)]
		for layout in Run.LARGE:
			_check(route.count(layout) == 1, "Visit each large dungeon once by floor eight")
		for kind in Run.TROOPS:
			_check(kind in run.lineup(), "Mixed party includes " + kind)
		var grid: AStarGrid2D = room.crypt.paths
		var start := _cell(player.position)
		var tiles := 0
		var reachable := true
		var dungeon = room.crypt.dungeon
		for z in dungeon.rows.size():
			for x in dungeon.rows[z].length():
				if dungeon.rows[z][x] not in ["#", "O"]:
					tiles += 1
					var cell := _cell(dungeon._point(x, z))
					reachable = reachable and not grid.get_id_path(start, cell).is_empty()
		_check(reachable and tiles >= 100, "Every open tile is connected")
		print(button.text, ": ", tiles, " open tiles, ", grid.get_id_path(start, _cell(room.crypt.exit_point)).size(), " waypoints")
		var start_z := player.position.z
		await _walk([KEY_W], 16)
		_check(player.position.z < start_z - 0.6, "Spawn is clear")
		await _tap(KEY_ESCAPE)
		await _click(room.actions.get_node("Retry"))
		_bind_room()
		_check(room.crypt.layout == Run.LARGE[i], "Retry keeps the chosen route")
		room._leave()
		await process_frame


func _cell(point: Vector3) -> Vector2i:
	return Vector2i((Vector2(point.x, point.z) * 2.0).round())


func _setup() -> void:
	var run := Run.new()
	run.world_seed = 20
	main._start_descent(run)
	_bind_room()
	_isolate_targets()
	await _walk([], 4)


func _weapons() -> void:
	await _setup()
	var enemies: Node3D = room.crypt.get_node("Enemies")
	var front: CharacterBody3D = enemies.get_child(0)
	var back: CharacterBody3D = enemies.get_child(1)
	var side: CharacterBody3D = enemies.get_child(2)
	enemies.get_child(6).position.x = 2.5
	front.position = Vector3(0, 0, 6)
	back.position = Vector3(0, 0, 3)
	side.position = Vector3(2, 0, 4)
	await _tap(KEY_3)
	await _walk([], 14)
	_check(player.weapon == Weapon.RIVETER and player.loaded == 36, "Key 3 equips a full automatic magazine")
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 14)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(player.loaded == 33 and front.health == 21, "Hold trigger to fire three rivets at the first target")
	_check(back.health == back.max_health, "Rivets stop at the first enemy")
	_mouse(MOUSE_BUTTON_WHEEL_DOWN, true)
	_mouse(MOUSE_BUTTON_WHEEL_DOWN, false)
	await _walk([], 14)
	_check(player.weapon == Weapon.LANCE and player.loaded == 4, "Scroll down selects the lance")
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 3)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(room.kills == 2 and side.health == side.max_health, "Lance pierces two enemies in line")
	await _tap(KEY_3)
	_check(player.loaded == 33, "Keep partially used magazine")
	await _tap(KEY_R)
	await _walk([], 83)
	_check(player.loaded == 36, "Reload fills larger magazine")
	await _tap(KEY_5)
	await _walk([], 14)
	side.position = Vector3(0, 0, 3)
	var neighbor: CharacterBody3D = enemies.get_child(1)
	neighbor.position = Vector3(1.7, 0, 3)
	await _walk([], 2)
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 3)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(player.loaded == 2 and player.arsenal.missiles.size() == 1 and room.kills == 2, "Ember has flight time")
	await _tap(KEY_4)
	await _walk([], 23)
	_check(room.kills == 4 and player.weapon == Weapon.LANCE, "Splash hits the group after switching guns")
	_check(player.loaded == 4 and player.barrage_time > 0, "Lance recovers while other guns fire")
	_check(player.arsenal.rounds[Weapon.LAUNCHER] == 2 and player.arsenal.recovery[Weapon.LAUNCHER] < 0.15,
			"Swapping before impact grants no launcher recovery for its own kills")
	var covered: CharacterBody3D = enemies.get_child(0)
	covered.position = Vector3(5, 0, -1.5)
	player.position = Vector3(5, 0, 3)
	await _walk([], 40)
	player._shoot()
	player.arsenal._explode(player, Vector3(5, 1, 0.6))
	_check(covered.health == covered.max_health, "Wall stops beam and splash")
	room._leave()
	await process_frame


func _attacks() -> void:
	for kind in Run.TROOPS:
		var run := Run.new()
		run.entry = Run.Layout.GARDEN
		main._start_descent(run)
		_bind_room()
		var foe: CharacterBody3D
		for enemy in room.crypt.get_node("Enemies").get_children():
			enemy.set_physics_process(false)
			if enemy.kind == kind:
				foe = enemy
		foe.position = player.position + Vector3.FORWARD * (1.7 if kind == "bomber" else 6.0)
		foe.set_physics_process(true)
		await _walk([], 16)
		_check(foe.windup > 0, "Wind-up for " + kind)
		# First activation is staggered by spawn index in large rooms.
		var ticks_to_fire := ceili(foe.windup * 60.0) + 1
		match kind:
			"hunter":
				_check(is_instance_valid(foe.sight), "Laser before the shot")
				await _walk([KEY_D], 20)
				await _walk([], 45)
				_check(player.health == 100, "Sidestep the locked shot")
			"weaver":
				await _walk([], 85)
				_check(player.slowed > 0 and player.health == 94, "Web deals damage and slows")
				foe.set_physics_process(false)
				await _walk([], 110)
				_check(player.slowed == 0, "Web wears off")
			"bomber":
				_check(room.hud.explosive, "Warn for blast")
				await _walk([], 42)
				_check(player.health == 79 and room.kills == 1, "Explosion counts one defeat")
			"maw":
				_check(room.hud.danger, "Mark target's feet")
				await _walk([KEY_A], 36)
				await _walk([], 35)
				_check(player.health == 100 and not room.hud.danger, "Escape before the eruption")
			"wisp":
				await _walk([], ticks_to_fire)
				_check(foe.attacks == 1 and absf(foe.position.x - player.position.x) > 3, "Wisp blinks sideways")
			"prism":
				await _walk([], ticks_to_fire)
				_check(room.hazards.bolts.size() == 5, "Fire a prism volley")
				await _walk([], 105)
				_check(1 in room.hazards.bounces, "Prism shots reflect off the wall")
		room._leave()
		await process_frame


func _checkpoint() -> void:
	var checkpoint = main.checkpoint
	var legacy := {"version":1,"seed":20,"depth":3,"life":77,"ammo":12,"slot":1,
			"slain":17,"ranks":{"armor":1},"ward":false}
	var old: Run = checkpoint._decode(JSON.stringify(legacy))
	_check(old and old.depth == 3 and old.entry == Run.Layout.CRYPT and not old.cache, "Upgrade old format in memory")
	var run := Run.new()
	run.entry = Run.Layout.FOUNDRY
	main._start_descent(run)
	_bind_room()
	player.equip(Weapon.LANCE)
	player.loaded -= 1
	run.advance(run.offers()[0], player, room.total)
	_check(checkpoint.save(run) == OK, "Save after a large floor")
	var loaded: Run = checkpoint.read()
	_check(loaded and loaded.slot == Weapon.LANCE and loaded.entry == run.entry and loaded.cache == run.cache and loaded.slain == 80,
			"Persist barrage blessing, active gun, kills and initial route")
	var invalid: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(checkpoint.path))
	invalid.slain = Run.LARGE_COUNT + Run.MAX_RESERVE + 1
	_check(not checkpoint._decode(JSON.stringify(invalid)), "Reject more kills than the largest dungeon")
	DirAccess.remove_absolute(checkpoint.path)
	room._leave()
	await process_frame
