extends "res://tests/descent.gd"

const Run := preload("res://scripts/crypt/run.gd")

func _run() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	main.profile.path = ""
	root.add_child(main)
	await process_frame
	for i in Run.LARGE.size():
		var run := Run.new()
		run.entry = Run.LARGE[i]
		run.world_seed = 20
		main._start_descent(run)
		_bind_room()
		await _walk([], 4)
		await _tap([KEY_3, KEY_4, KEY_5][i % 3])
		await _navigate()
		print(Run.AREAS[run.entry], ": ", room.kills, "/", room.total, ", HP ", player.health, ", portal ", room.blessings.visible)
		_check(room.kills == 80 and room.kills == room.total and room.blessings.visible, "Clear " + Run.AREAS[run.entry])
		if not room.blessings.visible:
			for enemy in room.crypt.get_node("Enemies").get_children():
				print("  ", player.position, " -> ", enemy.kind, " ", enemy.position)
		room._leave()
		await process_frame
	OS.delay_msec(100)
	print("Traverse: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _cell(point: Vector3) -> Vector2i:
	return Vector2i((Vector2(point.x, point.z) * 2.0).round())


func _navigate() -> void:
	# Use the game's walkable grid for directions. Only keyboard and mouse affect play.
	var firing := false
	var preferred: int = player.weapon
	var grid: AStarGrid2D = room.crypt.paths
	var last := player.position
	for step in 2200:
		if room.finished:
			break
		var distance := INF
		var destination: Vector3 = room.crypt.exit_point
		var aim := false
		for enemy in room.crypt.get_node("Enemies").get_children():
			var d := player.position.distance_to(enemy.position)
			var ray := PhysicsRayQueryParameters3D.create(player.camera.global_position, enemy.position + Vector3.UP, 1)
			var clear := player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
			if (clear and not aim) or (clear == aim and d < distance):
				aim = clear
				distance = d
				destination = enemy.position
		var stuck := step > 0 and not aim and last.distance_to(player.position) < 0.02
		if not aim:
			var path := grid.get_point_path(_cell(player.position), _cell(destination), true)
			if path.size() > 2:
				# Do not cut across a blocked corner on the way back to the gate.
				var p := path[1 if stuck else 2]
				destination = Vector3(p.x, 0, p.y)
		var direction := player.position.direction_to(destination)
		_rotate_guns(preferred, distance)
		_aim(atan2(-direction.x, -direction.z), -atan2(0.42, distance) if aim else 0.0)
		if aim != firing:
			_mouse(MOUSE_BUTTON_LEFT, aim)
			firing = aim
		var keys := []
		if not aim or distance > (1.8 if player.weapon == player.Weapon.AXE else 6.0):
			keys = [KEY_W, KEY_SHIFT]
			if stuck and not room.hazards.cleared:
				keys.append(KEY_D)
		elif room.hud.danger:
			keys = [KEY_S, KEY_SPACE]
		last = player.position
		await _walk(keys, 5)
	if firing:
		_mouse(MOUSE_BUTTON_LEFT, false)
