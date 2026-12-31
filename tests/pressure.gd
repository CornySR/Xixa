extends "res://tests/monsters.gd"

# Compare the same entrance positions across revisions at 60 physics ticks/s.
# This is a stationary stress probe, not a prediction of difficulty while playing.
const SEEDS := [20, 43, 76]
const LIMIT := 8 * 60


func _run() -> void:
	main = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	main.profile.path = ""
	main.checkpoint.path = ""
	root.add_child(main)
	await process_frame
	var lost := 0
	var ticks := 0
	for seed_value in SEEDS:
		for entry in Run.LARGE:
			var run := Run.new()
			run.entry = entry
			run.world_seed = seed_value
			main._start_descent(run)
			_bind_room()
			await _walk([], 4)
			_aim(PI, 0)
			player._shoot()
			_check(player.has_fired and room.kills == 0 and player.hit_time == 0, "One shot into the rear wall")
			var first := LIMIT
			for i in LIMIT:
				await physics_frame
				if player.health < 100:
					first = mini(first, i + 1)
				if player.health <= 0:
					break
			lost += 100 - player.health
			ticks += first
			print("%d %s: %d HP, first contact %d ticks" % [seed_value, Run.AREAS[entry], 100 - player.health, first])
			await _end()
	var samples := float(SEEDS.size() * Run.LARGE.size())
	print("Pressure: %.2f HP lost, %.3f s to first hit (%d damage / %d ticks)" % [
			lost / samples, ticks / (samples * 60.0), lost, ticks])
	OS.delay_msec(100)
	quit(1 if failures else 0)
