extends "res://tests/monsters.gd"

const Profile := preload("res://scripts/progression/profile.gd")
const Checkpoint := preload("res://scripts/crypt/checkpoint.gd")
const Dungeons := preload("res://scripts/crypt/dungeons.gd")


func _run() -> void:
	main = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	main.profile.path = ""
	main.checkpoint.path = ""
	root.add_child(main)
	await process_frame
	_routes_and_art()
	_progress()
	await _haven()
	await _cathedral()
	await _marsh()
	await _fortress()
	for index in range(3, 6):
		await _keeper(index)
	main._visit_haven()
	var guide: Control = main.haven.guide
	guide.open(guide.Place.TROPHIES)
	await _click(guide.forward)
	_check(guide.awards()[6] and guide._entry(6)[3] == "3 / 3 Bosse", "Three bosses unlock new trophy")
	main._leave_haven()
	await process_frame
	OS.delay_msec(100)
	print("Blood & Chaos: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _routes_and_art() -> void:
	var run := Run.new()
	_check([run.layout(10), run.layout(11), run.layout(13)] == Run.LARGE.slice(3), "Guaranteed classical visits")
	for index in range(3, 6):
		run.entry = Run.LARGE[index]
		var layouts := []
		var bosses := []
		for at in range(1, 19):
			run.depth = at
			if at % 3 == 0:
				bosses.append(run.boss_type())
				continue
			if at <= 8:
				layouts.append(run.layout(at))
		_check(layouts[0] == run.entry and layouts.count(run.entry) == 1, "Selected entrance")
		_check(bosses[0] == index and bosses.all(func(id): return bosses.count(id) == 1), "Full boss rotation")
		var map: Array = Dungeons.MAPS[index]
		var text := "".join(map)
		_check(map.all(func(row): return row.length() == map[0].length()) and text.count("S") == 1
				and text.count("E") == 1 and text.count("x") == 19, "One entrance, one gate, 19 groups")
		_check(text.length() - text.count("#") - text.count("O") > 200 and text.count("+") == 3
				and text.count("a") == 3, "Expanded map and supplies")
		for kind in Run.LOCALS[index - 3] + [Run.Bosses.IDS[index]]:
			var art: Texture2D = Enemy.TYPES[kind][0]
			_check(art.get_size() == Vector2(504, 108) and Home.BESTIARY.has(kind), "Sprite and guide for " + kind)
			var image := art.get_image()
			var frames := []
			for frame in 6:
				frames.append(hash(image.get_region(Rect2i(frame * 84, 0, 84, 108)).get_data()))
			_check(frames.count(frames[4]) == 1 and frames.count(frames[5]) == 1, "Distinct warning and strike " + kind)
		run.depth = 1
		var lineup := run.lineup()
		_check(lineup.slice(19, 21) == Run.LOCALS[index - 3], "Both local species in the first trio")
		for group in Run.LOCALS:
			for id in group:
				_check(lineup.count(id) == (3 if group == Run.LOCALS[index - 3] else 0), "Local pack " + id)


func _progress() -> void:
	var book := Profile.new()
	for i in 3:
		book.keys.complete(i, 1, 101000 + i)
	var old := {"version": 4, "autosave": true, "xp": 80, "souls": 0, "chosen": ["focus"],
			"records": book.keys.records.slice(0, 3), "armory": book.armory.snapshot(), "haven": book.haven.snapshot()}
	for kind in Home.BESTIARY.keys().slice(0, 26):
		old.haven.slain[kind] = 2
	var parsed := book._decode(JSON.stringify(old))
	_check(parsed.keys.records == book.keys.records and parsed.haven.slain == old.haven.slain, "Migrate 26 species and 60 key records")
	_check(parsed.keys.available(3) == 1 and parsed.keys.available(4) == 1 and parsed.keys.available(5) == 1, "New keys start at +1")
	old.version = 5
	_check(book._decode(JSON.stringify(old)).is_empty(), "Reject missing rows in new data")
	old.records = book.keys.records
	for i in range(3, 6):
		for level in range(1, 21):
			book.keys.complete(i, level, 130000 + i)
		_check(book.keys.bonus_rank(i - 3) == 5 and book.keys.bonus_rank(i) == 5, "Higher rank wins without stacking")
	_check(book._decode(JSON.stringify(old)).keys.records == book.keys.records, "Round trip all six rows")
	old.records[5][19] = -2
	_check(book._decode(JSON.stringify(old)).is_empty(), "Validate final new record")
	var path := "user://blood-test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	var checkpoint := Checkpoint.new()
	checkpoint.path = path
	for index in range(3, 6):
		var run := Run.new()
		run.entry = Run.LARGE[index]
		_check(checkpoint.save(run) == OK, "Save new route")
		var restored := checkpoint.read()
		_check(restored.entry == run.entry and restored.lineup() == run.lineup() and not restored.legacy_floor, "New checkpoint stable")
		DirAccess.remove_absolute(path)
	var legacy := {"version":3, "life":85, "seed":20, "depth":8, "slain":140, "slot":3,
			"entry":4, "cache":false, "ranks":{}, "ward":false}
	var old_run := checkpoint._decode(JSON.stringify(legacy))
	_check(old_run.legacy_floor and old_run.layout(8) == Run.Layout.CLOISTER and old_run.layout(10) == Run.Layout.CATHEDRAL,
			"Keep old generated entrance and preview the extended descent")
	legacy.depth = 12
	_check(checkpoint._decode(JSON.stringify(legacy)).boss_type() == 0, "Keep old saved regent")
	legacy.entry = 9
	_check(not checkpoint._decode(JSON.stringify(legacy)), "No future route in an old checkpoint")


func _haven() -> void:
	main._visit_haven()
	var guide: Control = main.haven.guide
	for kind in Home.BESTIARY.keys().slice(0, 26):
		main.profile.haven.record(kind, 1)
	_check(guide.awards()[5] and not guide.awards()[6], "Keep existing Meisterjäger without new trophy")
	guide.open(guide.Place.GATE)
	_check(guide.items.slice(-3) == Run.LARGE.slice(3), "New routes at the Haven gate")
	await _click(guide.forward)
	await _click(guide.rows[(guide.items.size() - 1) % guide.ROWS])
	_bind_room()
	_check(room.run.entry == Run.Layout.FORTRESS, "Second page launches the fortress")
	await _end()


func _cathedral() -> void:
	await _start(["bell"], 8)
	await _attack()
	_check(hazards.bolts.size() == 3 and foe.moves.salvo == 2, "First chime")
	await _walk([], 30)
	_check(hazards.bolts.size() == 9 and hazards.velocities[1].x * hazards.velocities[7].x < 0, "Three sweeping fans")
	await _end()
	await _start(["sickle"])
	await _attack()
	_check(hazards.bolts.size() == 4 and hazards.bounces.all(func(n): return n == 2), "Four reflected wing shots")
	for i in 4:
		_check(hazards.bolts[i].position.x * hazards.velocities[i].x < 0, "Crossing path")
	await _walk([], 12)
	_check(absf(foe.position.x) > 0.3, "Glide after firing")
	await _end()


func _marsh() -> void:
	await _start(["toad"])
	await _attack()
	_check(hazards.circles.size() == 1 and hazards.circles[0].poison and hazards.danger(), "Poison warning")
	await _walk([], 2)
	_check(hazards.impact_time > 0 and hazards.poison_impact, "Specific warning beneath the crosshair")
	await _walk([KEY_D], 35)
	await _walk([], 65)
	_check(player.health == 100 and not fields.toxic and fields.clouds.size() == 1, "Leave the marked spot")
	await _end()
	await _start(["mosquito"])
	foe.set_physics_process(false)
	await _walk([KEY_D], 4)
	foe.set_physics_process(true)
	await _walk([KEY_D], 4)
	_check(foe.aim.x > 0.32 and foe.windup > 0, "Lead moving target")
	await _walk([KEY_A], 32)
	_check(hazards.bolts.size() == 3 and hazards.velocities[1].x > 0, "Changing direction dodges the volley")
	await _end()


func _fortress() -> void:
	await _start(["ballista"], 7.5)
	await _walk([], 6)
	_check(foe.moves.rails.size() == 2, "Parallel aiming lines")
	foe.wound(1, Vector3.ZERO, true)
	_check(foe.windup == 0 and foe.moves.rails.is_empty(), "Cancel both lines on interruption")
	await _walk([], 23)
	_check(foe.moves.rails.size() == 2, "Reacquire after interruption")
	await _walk([], 85)
	_check(hazards.bolts.size() == 6 and foe.moves.rails.is_empty(), "Three pairs from the rails")
	await _walk([], 52)
	_check(player.health == 100, "Centre lane stays open")
	await _end()
	await _start(["ram"], 4)
	await _attack()
	var origin := player.position
	await _walk([], 24)
	_check(player.health == 89 and player.position.z > origin.z + 0.3, "Ram knocks player back")
	await _end()
	await _start(["ram"], 4)
	await _walk([], 4)
	await _walk([KEY_D], 32)
	await _walk([], 60)
	_check(player.health == 100, "Sidestep the locked charge")
	await _end()


func _keeper(index: int) -> void:
	var run := Run.new()
	run.entry = Run.LARGE[index]
	run.depth = 3
	run.world_seed = 20
	main._start_descent(run)
	_bind_room()
	hazards = room.hazards
	fields = hazards.fields
	foe = room.hud.boss
	enemies = room.crypt.get_node("Enemies")
	for enemy in enemies.get_children():
		enemy.set_physics_process(false)
	await _walk([], 4)
	_check(foe.is_boss() and foe.kind == Run.Bosses.IDS[index] and foe.phase_route == index
			and room.hud.boss_name == Run.BOSSES[index] and room.crypt.keeper == index, "Direct boss and HUD")
	_check(not foe.elite and room.crypt.palette == run.entry, "Keeper theme and rank")
	var hp: int = player.health
	foe.wound(ceili(foe.max_health * 0.35), Vector3.ZERO)
	_check(hazards.phases.size() == 1 and hazards.phases[0].threshold == 2, "Two-thirds trigger")
	var phase: Dictionary = hazards.phases[0]
	await _tap(KEY_ESCAPE)
	var frozen: float = hazards.phase_time
	await _walk([], 10)
	_check(frozen == hazards.phase_time and paused, "Pause phase and markers")
	await _tap(KEY_ESCAPE)
	match index:
		3:
			hazards.mirror = true
			_check(phase.markers.size() == 2 and hazards.bolts.is_empty(), "Golden lane before curtain")
			await _walk([], 85)
			_check(hazards.bolts.size() == 18 and hazards.bounces.all(func(n): return n == 0), "Unreflected organ curtain")
			_check(hazards.bolts.all(func(b): return absf(b.position.x) > 1.5), "Visible gap")
			await _walk([], 245)
			_check(player.health == hp and hazards.phases.is_empty(), "Safe lane through two waves")
		4:
			_check(hazards.circles.size() == 1 and fields.clouds.is_empty(), "First spore warning")
			await _walk([KEY_W], 98)
			_check(fields.clouds.size() >= 1 and not hazards.circles.is_empty(), "Successive poison patches")
			_check(fields.clouds[0].circle.position.z - hazards.circles[-1].marker.position.z > 3, "Trail follows player")
			await _walk([KEY_W], 58)
			_check(fields.clouds.size() == 3 and player.health == hp and hazards.phases.is_empty(), "Outrun poison trail")
		5:
			_check(phase.markers.size() == 4 and hazards.bolts.is_empty(), "Skulls before crossfire")
			_check(phase.rays.size() == 4, "Four warning lines even with skulls outside the camera")
			var first: Vector3 = phase.lock
			var aim: Vector3 = phase.rays[0].basis.z
			await _walk([KEY_A], 32)
			await _walk([], 55)
			_check(phase.wave == 1 and phase.lock != first and hazards.bolts.size() == 12, "Lock second crossfire independently")
			_check(aim.is_equal_approx(hazards.velocities[1].normalized()) and phase.rays[0].basis.z != aim,
					"First volley follows its warning while the second retargets")
			await _walk([], 65)
			_check(hazards.phases.is_empty() and hazards.bolts.size() >= 12, "Fire second crossfire")
	foe.wound(ceili(foe.max_health * 0.35), Vector3.ZERO)
	foe.wound(1, Vector3.ZERO)
	_check(hazards.phases.size() == 1 and hazards.phases[0].threshold == 1, "One-third trigger exactly once")
	var gold: int = main.profile.haven.coins
	var id: String = foe.kind
	foe.wound(10000, Vector3.ZERO)
	_check(main.profile.haven.coins == gold + 10 and main.profile.haven.slain[id] == 1, "Boss reward and species")
	for other in enemies.get_children():
		other.wound(10000, Vector3.ZERO)
	await _walk([], 3)
	_check(hazards.cleared and hazards.get_child_count() == 0 and hazards.phases.is_empty(), "Clean portal")
	await _end()
