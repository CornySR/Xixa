extends SceneTree

const Run := preload("res://scripts/crypt/run.gd")

func _initialize() -> void:
	_measure.call_deferred()


func _measure() -> void:
	var main := (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate()
	main.profile.path = ""
	main.checkpoint.path = ""
	root.add_child(main)
	if "--haven" in OS.get_cmdline_user_args():
		await _measure_haven(main)
		return
	var run := Run.new()
	run.world_seed = 20
	var large := "--large" in OS.get_cmdline_user_args()
	if large:
		run.entry = Run.Layout.GARDEN
		run.slot = Run.Arsenal.Weapon.RIVETER
	else:
		run.depth = 15
	if "--talents" in OS.get_cmdline_user_args():
		main.profile.character.award(3800)
		for id in ["thirst", "pursuit", "resolve", "nova", "focus", "tempo", "aim", "precision",
				"fuse", "range", "chain", "grinder", "chill", "ice", "lightning", "harvest"]:
			if not main.profile.character.learn(id):
				push_error("Talent setup failed: " + id)
				quit(1)
				return
		main.profile.character.souls = 9
	if "--mods" in OS.get_cmdline_user_args():
		var book = main.profile.armory
		for id in ["vent", "drum", "razor", "storm", "fork"]:
			book.collect(id, 6 if id == "fork" else 3)
			if not book.install(Run.Arsenal.Weapon.RIVETER, book.slot_of(id), id):
				push_error("Armory setup failed: " + id)
				quit(1)
				return
		run.slot = Run.Arsenal.Weapon.RIVETER
	if "--key" in OS.get_cmdline_user_args():
		for level in range(1, 12):
			main.profile.keys.complete(0, level, 0)
		run.start_key(0, 12, true, main.profile.keys)
	main._start_descent(run)
	var room: Control = main.room
	room.knight.effects.rng.seed = 20
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for enemy in room.crypt.get_node("Enemies").get_children():
		enemy.active = true
	for frame in 45:
		await RenderingServer.frame_post_draw
	var previous := Time.get_ticks_usec()
	var samples := PackedFloat64Array()
	var peak := 0
	var barrage := "--barrage" in OS.get_cmdline_user_args()
	if barrage:
		room.knight.barrage(8)
	var slow_frames := {}
	var remains: Node3D = room.crypt.get_node("Remains")
	Input.action_press("attack")
	for frame in 240:
		# Six additional bursts of blood and debris during combat.
		if frame % 40 == 0:
			remains.splatter(room.knight.position + Vector3(0, 1, -5), Vector3.FORWARD, true)
			if barrage:
				var source: Vector3 = room.knight.position + Vector3(0, 0.87, -7)
				room.hazards.burst(source, Vector3.BACK, 32, TAU / 32, 4.4, true)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples.append((now - previous) / 1000.0)
		if samples[-1] > 20.0:
			slow_frames[frame] = snappedf(samples[-1], 0.01)
		previous = now
		peak = maxi(peak, room.hazards.bolts.size())
	Input.action_release("attack")
	print("240 frames at %s, %d enemies, %d peak bolts, %d kills, %d HP" % [
		DisplayServer.window_get_size(), room.total, peak, room.kills, room.knight.health])
	_report(samples, slow_frames)
	var valid := not paused and peak >= (80 if barrage else 1)
	room._show_overlay("Pause")
	room._leave()
	for frame in 10:
		await process_frame
	quit(0 if valid else 1)


func _measure_haven(main: Node) -> void:
	main._visit_haven()
	var hub: Control = main.haven
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for frame in 45:
		await RenderingServer.frame_post_draw
	var previous := Time.get_ticks_usec()
	var samples := PackedFloat64Array()
	var slow_frames := {}
	Input.action_press("move_up")
	for frame in 240:
		if frame == 86:
			Input.action_release("move_up")
		if frame >= 86:
			hub.hero.rotate_y(TAU / 154)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples.append((now - previous) / 1000.0)
		if samples[-1] > 20.0:
			slow_frames[frame] = snappedf(samples[-1], 0.01)
		previous = now
	print("240 frames in Haven at %s, final position %s" % [DisplayServer.window_get_size(), hub.hero.position])
	_report(samples, slow_frames)
	var valid: bool = not hub.guide.browsing and hub.hero.position.z < 2
	main._leave_haven()
	for frame in 10:
		await process_frame
	quit(0 if valid else 1)


func _report(samples: PackedFloat64Array, slow_frames: Dictionary) -> void:
	samples.sort()
	print("Frame intervals (ms): median %.2f, p95 %.2f, max %.2f" % [
		samples[119], samples[227], samples[239]])
	print("Frames above 20 ms: ", slow_frames)
