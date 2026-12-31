extends "res://tests/monsters.gd"

const Weapon := Run.Arsenal.Weapon


func _run() -> void:
	main = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	main.profile.path = ""
	main.checkpoint.path = ""
	root.add_child(main)
	await process_frame
	await _pursuit()
	await _flanks()
	await _crossfire()
	await _shield()
	await _trigger()
	await _feedback()
	await _projectile()
	OS.delay_msec(100)
	print("Combat: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _pursuit() -> void:
	for armed in [false, true]:
		await _start(["guard"], 8.0)
		player.has_fired = armed
		var first := 0
		var warning := 0
		for i in 300:
			await physics_frame
			if foe.windup > 0:
				warning += 1
			if player.health < 100:
				first = i + 1
				break
		_check(first > 0 and abs(first - (186 if armed else 251)) <= 3, "Approach from 8 m, fired = %s" % armed)
		_check(warning >= 34 and player.health == 84, "Full warning and one ordinary hit")
		_check(not armed or foe.sprint <= 0, "Opening sprint spent")
		await _end()
	await _start(["guard"], 4.0)
	player.has_fired = true
	await _walk([], 45)
	_check(foe.windup > 0, "Guard commits to a swing")
	await _walk([KEY_S, KEY_SHIFT], 40)
	_check(foe.attacks == 1 and player.health == 100, "Retreat beats the committed swing")
	await _end()


func _flanks() -> void:
	for kind in ["hound", "leech", "shade"]:
		await _start([kind, kind], 8.0)
		var other := enemies.get_child(1)
		other.position = foe.position
		other.position.x -= 0.6
		foe.position.x += 0.6
		other.set_physics_process(true)
		player.has_fired = true
		await _walk([], 27)
		_check(foe.position.x > 1.0 and other.position.x < -1.0, "Opposite flanks for " + kind)
		_check(foe.position.distance_to(player.position) < 6.7, "Flank also closes distance for " + kind)
		await _end()


func _crossfire() -> void:
	for kind in Enemy.SKIRMISHERS:
		await _start([kind], 7.0)
		player.has_fired = true
		await _attack()
		var start: Vector3 = foe.position
		var locked: Vector3 = foe.aim
		_check(foe.recovery <= foe.rest * 0.73, "Shorter recovery for " + kind)
		if kind == "bell":
			await _walk([], 18)
			_check(foe.moves.salvo > 0 and absf(foe.position.x) < 0.01, "Finish the salvo before moving")
		await _walk([], 36)
		_check(absf(foe.position.x - start.x) > 0.6 and foe.aim == locked, "Move between volleys for " + kind)
		for i in 80:
			if foe.windup > 0:
				break
			await physics_frame
		_check(foe.windup > 0 and foe.aim.dot(locked) < 0.999, "Acquire a fresh angle for " + kind)
		await _end()


func _shield() -> void:
	await _start(["bastion"], 7.0)
	var sheet: Texture2D = foe.sprite.texture
	foe.wound(40, Vector3.ZERO)
	_check(foe.health == 74 and foe.impact == Enemy.Impact.SHIELD and room.last_impact.has(room.DEFLECT),
			"Deflection uses metal feedback and absorbs three quarters")
	foe.wound(128, Vector3.ZERO)
	_check(foe.health == 42 and foe.shield_broken and foe.sprite.texture != sheet
			and foe.sprite.texture.get_size() == sheet.get_size(), "Shield breaks exactly at half life")
	_check(foe.impact == Enemy.Impact.BREAK and room.last_impact.has(room.SHATTER), "Break has its own sound")
	foe.health += 20
	foe.wound(16, Vector3.ZERO)
	_check(foe.health == 46 and foe.impact == Enemy.Impact.FLESH, "Healing cannot restore armor")
	await _walk([], 20)
	_check(foe.velocity.z > 3.2 and foe.sprite.offset == Vector2.ZERO, "Exposed pursuit and settled sprite")
	await _end()


func _tap_fire() -> void:
	_mouse(MOUSE_BUTTON_LEFT, true)
	_mouse(MOUSE_BUTTON_LEFT, false)


func _trigger() -> void:
	await _start(["guard"], 6.0)
	foe.set_physics_process(false)
	_aim(PI, 0)
	var view: Basis = player.camera.global_basis
	_tap_fire()
	await _walk([], 2)
	_check(player.loaded == 1 and not player.right_barrel and player.flash.light_energy > 0, "Left barrel and immediate light")
	_check(player.hit_time == 0 and player.kill_time == 0 and player.camera.global_basis.is_equal_approx(view),
			"Miss keeps aim stable and gives no hit signal")
	_tap_fire()
	await _walk([], 16)
	_check(player.loaded == 1 and player.attack_ticks == 0, "Early tap expires")
	_tap_fire()
	await _walk([], 2)
	_check(player.loaded == 1, "Late tap cannot skip the cooldown")
	await _walk([], 4)
	_check(player.loaded == 0 and player.right_barrel, "Buffered tap fires the other barrel exactly once")
	await _walk([], 22)
	var brass: Array = room.hud.guns.brass
	_check(player.reload_time > 0 and brass.size() == 2, "Reload ejects both shells")
	paused = true
	var age: float = brass[0].age
	for i in 4:
		await process_frame
	_check(age == brass[0].age, "Pause freezes brass")
	paused = false
	await _walk([], 46)
	_check(brass.is_empty() and player.loaded == 2 and player.recoil == 0, "Full reset after reload")
	_tap_fire()
	player.equip(Weapon.RIVETER)
	await _walk([], 14)
	_check(player.loaded == 36 and player.attack_ticks == 0, "Switch discards tap")
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 72)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(brass.size() > 2 and brass.size() <= 10 and not brass[0].shell, "Bounded automatic ejection")
	await _end()


func _feedback() -> void:
	await _start(["guard", "guard"], 6.0)
	player.equip(Weapon.RIVETER)
	await _walk([], 14)
	_tap_fire()
	await _walk([], 2)
	_check(foe.health == 55 and player.hit_time > 0 and player.kill_time == 0 and room.last_impact.has(room.HIT),
			"Normal rivet damage and hit response")
	_check(foe.sprite.offset.y > 0, "Visible recoil on the enemy sprite")
	player.effects.strike(foe, 100, Vector3.FORWARD)
	_check(player.kill_time > 0 and room.last_impact.has(room.CRUNCH), "Direct kill gets its own hit marker and sound")
	var voices := room.get_node("View").get_child_count()
	for i in 24:
		room._impact_sound(room.CRUNCH)
	_check(room.get_node("View").get_child_count() == voices, "Crowd hit cannot stack identical sounds")
	await _walk([], 14)
	_check(player.hit_time == 0 and player.kill_time == 0, "Markers settle")
	await _end()

func _projectile() -> void:
	await _start(["guard", "guard"], 6.0)
	foe.set_physics_process(false)
	player.equip(Weapon.LAUNCHER)
	await _walk([], 14)
	var origin: Vector3 = player.camera.global_position
	var aim: Vector3 = -player.camera.global_basis.z
	player._shoot()
	var missile: Sprite3D = player.arsenal.missiles[0]
	_check(not missile.visible, "No full-screen projectile on spawn")
	await _walk([], 4)
	_check(missile.visible and missile.offset.length() > 0 and missile.pixel_size < 0.012,
			"Projectile emerges from the barrel")
	_check((missile.position - origin).normalized().dot(aim) > 0.9999, "Flight stays on target")
	await _walk([], 9)
	_check(missile.offset.is_zero_approx() and is_equal_approx(missile.pixel_size, 0.012), "Sprite settles on flight path")
	await _walk([], 10)
	_check(player.arsenal.missiles.is_empty() and player.kill_time > 0, "Direct blast confirms the kill")
	await _end()
