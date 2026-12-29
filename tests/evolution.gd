extends "res://tests/descent.gd"

const Character := preload("res://scripts/progression/character.gd")
const Profile := preload("res://scripts/progression/profile.gd")
const Run := preload("res://scripts/crypt/run.gd")

var path := "user://test-character-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]


func _run() -> void:
	_test_tree()
	await _test_ui()
	_test_profile()
	await _combat()
	await _weapon_hits()
	await _elements()
	await _bursts()
	OS.delay_msec(100)
	print("Evolution: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_tree() -> void:
	var hero := Character.new()
	_check(hero.level == 1 and hero.points() == 0 and not hero.learn("focus"), "No free initial purchase")
	hero.award(49)
	_check(hero.level == 1, "Level two needs 50 XP")
	hero.award(1)
	_check(hero.points() == 1 and not hero.learn("glass"), "Respect prerequisites")
	_check(hero.learn("focus") and not hero.learn("focus"), "Learn once per point")
	hero.award(75)
	_check(hero.level == 3 and hero.points() == 1, "Cumulative threshold at 125 XP")
	hero.award(100000)
	_check(hero.level == 17 and hero.xp == 3800 and hero.points() == 15, "Cap and multi-level XP")
	_check(not hero.learn("unknown"), "Reject unknown talents")
	for branch in Character.TREE:
		for side in 2:
			hero.reset()
			for i in [0, 1 + side, 3 + side, 5]:
				_check(hero.learn(branch[i]), "Unlock either path to " + branch[i])
			_check(hero.points() == 12, "Four nodes cost four points")
	hero.reset()
	for i in 16:
		_check(hero.learn(Character.TALENTS.keys()[i]), "Spend available points")
	_check(not hero.learn("powder") and hero.points() == 0, "Never exceed point budget")
	hero.reset()
	_check(hero.points() == 16 and hero.xp == 3800 and hero.souls == 0, "Free reset retains XP")


func _new_main() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	main.profile.path = path
	main.checkpoint.path = path + ".run"
	root.add_child(main)
	await process_frame


func _test_ui() -> void:
	await _new_main()
	await _click(main.menu.get_node("Options/Talents"))
	var tree: Control = main.talents
	_check(tree.visible and paused and tree.nodes.size() == 24, "Open tree from menu")
	await _tap(KEY_ESCAPE)
	_check(not tree.visible and not paused and main.menu.get_node("Options/Talents").has_focus(), "Restore menu focus")
	await _click(main.menu.get_node("Options/Start"))
	_bind_room()
	await _walk([], 4)
	# Play the first floor exclusively via input before spending anything.
	await _play_through()
	var hero: Character = main.profile.character
	_check(hero.xp == 105 and hero.level == 2, "Eight kills plus the portal award 105 XP")
	_check(not FileAccess.file_exists(path), "No implicit disk writes")
	await _tap(KEY_T)
	_check(tree.visible and paused and room.skills_open and tree.reset_button.disabled, "Open from results")
	await _click(tree.nodes["thirst"])
	await _click(tree.nodes["focus"])
	_check(hero.has("thirst") and not hero.has("focus") and hero.points() == 0, "One purchase via mouse")
	await _click(tree.save_button)
	_check(main.profile.autosave and FileAccess.file_exists(path), "Opt into autosave")
	await _tap(KEY_T)
	_check(paused and room.blessings.visible and not tree.visible, "Return to portal without advancing")
	await _tap(KEY_1)
	_bind_room()
	await _walk([], 5)
	_check(room.run.depth == 2 and player.character == hero and not paused, "Carry character across floors")
	var enemy: CharacterBody3D = room.crypt.get_node("Enemies").get_child(0)
	var pos := enemy.position
	await _tap(KEY_T)
	await _walk([KEY_W], 12)
	_check(tree.visible and paused and enemy.position.distance_to(pos) < 0.1, "Tree freezes gameplay")
	await _tap(KEY_ESCAPE)
	_check(not tree.visible and not paused, "Close direct tree back to gameplay")
	await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Talents"))
	await _tap(KEY_ESCAPE)
	_check(paused and room.actions.visible and room.actions.get_node("Talents").has_focus(), "Back to pause")
	await _tap(KEY_ESCAPE)
	player.take_damage(999)
	await process_frame
	await _click(room.actions.get_node("Retry"))
	_bind_room()
	_check(hero.xp == 105 and player.character.has("thirst") and room.run.ranks.is_empty(), "Keep character after death")
	await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Menu"))
	await _tap(KEY_T)
	await _click(tree.reset_button)
	_check(hero.points() == 0, "Ask before resetting")
	await _click(tree.reset_button)
	_check(hero.points() == 1 and not hero.has("thirst"), "Refund in the menu")
	tree.nodes["focus"].grab_focus()
	await _tap(KEY_ENTER)
	_check(hero.has("focus"), "Spend with Enter")
	await _tap(KEY_ESCAPE)
	main.queue_free()
	await process_frame
	await _new_main()
	_check(main.profile.autosave and main.profile.character.has("focus") and main.profile.character.xp == 105, "Reload character on app restart")
	main.profile.character.award(20)
	main.profile.flush()
	var reloaded := Profile.new()
	reloaded.path = path
	reloaded.open()
	_check(reloaded.character.xp == 125 and reloaded.character.points() == 1, "Reload earned points")
	_check(main.profile.toggle() and not main.profile.autosave, "Turn autosave off")
	var previous := FileAccess.get_file_as_string(path)
	main.profile.character.award(50)
	main.profile.flush()
	_check(FileAccess.get_file_as_string(path) == previous, "Honor opt-out")
	main.queue_free()
	await process_frame


func _test_profile() -> void:
	var store := Profile.new()
	store.path = path
	var good: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for bad in [["version", 10], ["xp", -1], ["xp", 37.5], ["xp", 4000], ["chosen", ["glass"]],
			["chosen", ["focus", "focus"]], ["chosen", ["bad-id"]], ["souls", 4], ["autosave", 1]]:
		var test := good.duplicate(true)
		test[bad[0]] = bad[1]
		_check(store._decode(JSON.stringify(test)).is_empty(), "Reject malformed " + bad[0])
	store.open()
	var temp := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	temp.store_string("unfinished")
	temp.close()
	_check(not store.toggle() and FileAccess.get_file_as_string(path + ".tmp") == "unfinished", "Keep interrupted save")
	DirAccess.remove_absolute(path + ".tmp")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{")
	file.close()
	_check(not store.toggle(), "Detect externally changed profile")
	var damaged := Profile.new()
	damaged.path = path
	damaged.open()
	_check(not damaged.toggle() and FileAccess.get_file_as_string(path) == "{", "Protect corrupt profile")
	DirAccess.remove_absolute(path)


func _setup(ids: Array) -> void:
	await _new_main()
	var hero: Character = main.profile.character
	hero.award(3800)
	for id in ids:
		_check(hero.learn(id), "Set up " + id)
	main._start_descent()
	_bind_room()
	for enemy in room.crypt.get_node("Enemies").get_children():
		enemy.set_physics_process(false)
	await _walk([], 4)


func _dispose() -> void:
	room._leave()
	main.queue_free()
	await process_frame


func _combat() -> void:
	await _setup(Character.TREE[0] + Character.TREE[1])
	var hero: Character = player.character
	_check(player.max_health == 50 and player.health == 50, "Glass halves maximum and current life")
	_check(is_equal_approx(hero.weapon_factor(15, 50, false), 1.8), "Blood rage threshold is strictly below 30 percent")
	_check(is_equal_approx(hero.weapon_factor(14, 50, false), 3.6), "Combine rage and glass")
	player.health = 20
	player.take_damage(12)
	_check(player.health == 11, "Resolve reduces low-life damage")
	var target: CharacterBody3D = room.crypt.get_node("Enemies").get_child(0)
	target.position = player.position + Vector3.FORWARD * 2
	target.wound(500, Vector3.FORWARD)
	_check(player.health == 17 and player.pursuit_time > 0, "Life steal plus close kill and speed")
	_check(player.effects.bursts.size() == 1, "Close kill triggers nova")
	_check(is_equal_approx(player.reload_duration, 0.704), "Reload bonus")
	_check(is_equal_approx(hero.critical_chance(), 0.1), "Critical chance from focus")
	player._shoot()
	_check(is_equal_approx(player.cooldown, 0.49 * 0.85), "Faster shots")
	player.health = 14
	var run: Run = room.run
	run.advance(run.offers().filter(func(id): return id != "feast" and id != "heart")[0], player, room.total)
	_check(run.life == 78, "Normalize life before storing a checkpoint with glass")
	await _dispose()


func _weapon_hits() -> void:
	await _setup(["focus"])
	var hero: Character = player.character
	var target: CharacterBody3D = room.crypt.get_node("Enemies").get_child(0)
	target.health = 1000
	var rng: RandomNumberGenerator = player.effects.rng
	rng.seed = 20
	# Replay one normal and one critical roll to isolate each talent.
	var normal := -1
	var critical := -1
	for i in 100:
		var before := rng.state
		if rng.randf() < hero.critical_chance():
			critical = before
		else:
			normal = before
		if normal != -1 and critical != -1:
			break
	target.position = Vector3(0, 0, 4)
	await _walk([], 2)
	rng.state = normal
	player._shoot()
	var wide: int = 1000 - target.health
	_check(hero.learn("aim"), "Unlock steadier aim")
	rng.state = normal
	player._shoot()
	var tight: int = 1000 - wide - target.health
	_check(wide > 0 and tight > wide and tight <= 120, "Tighter spread lands more pellets at six meters")
	rng.state = critical
	var hp: int = target.health
	player.effects.strike(target, 10, Vector3.FORWARD)
	_check(target.health == hp - 15 and player.critical_time > 0, "Focus crit and feedback")
	_check(hero.learn("precision"), "Unlock precision")
	rng.state = critical
	player.effects.strike(target, 10, Vector3.FORWARD)
	_check(target.health == hp - 35, "Precision doubles a critical hit")
	await _dispose()


func _elements() -> void:
	await _setup(Character.TREE[3])
	var hero: Character = player.character
	var effects: Node3D = player.effects
	var group: Node3D = room.crypt.get_node("Enemies")
	var target: CharacterBody3D = group.get_child(0)
	var secondary: CharacterBody3D = group.get_child(1)
	secondary.position = target.position + Vector3.RIGHT * 1.5
	effects.strike(target, 10, Vector3.FORWARD)
	_check(target.health == 62 and target.frost_factor == 0.5 and target.frost_time > 0, "Ice slow")
	effects.strike(target, 10, Vector3.FORWARD)
	_check(target.health == 50 and target.mark_time > 0, "Marked follow-up hit gains 20 percent")
	effects.strike(target, 2, Vector3.FORWARD)
	effects.strike(target, 2, Vector3.FORWARD)
	_check(secondary.health == 37, "Fourth hit arcs to another target")
	player.health = 80
	hero.souls = 9
	effects.strike(target, 100, Vector3.FORWARD)
	_check(player.health == 84 and hero.souls == 0 and effects.spirit != null, "Drain and summon")
	await _walk([], 25)
	_check(secondary.health == 10, "Spirit fires on nearby visible enemy")
	effects.lifetime = 0.01
	await _walk([], 3)
	_check(not effects.spirit, "Spirit expires")
	effects.strike(secondary, 1, Vector3.FORWARD)
	secondary.recovery = 5.0
	secondary.set_physics_process(true)
	await _walk([], 125)
	_check(secondary.frost_time == 0 and secondary.mark_time > 0 and secondary.sprite.modulate.b > 1.0,
			"Mark stays visible after slow expires")
	await _walk([], 120)
	_check(secondary.mark_time == 0 and secondary.sprite.modulate == Color.WHITE, "Mark expires after four seconds")
	await _dispose()


func _bursts() -> void:
	await _setup(Character.TREE[2])
	var hero: Character = player.character
	_check(is_equal_approx(hero.blast_power(), 1.25) and is_equal_approx(hero.blast_radius(), 1.25), "Blast bonuses stack")
	_check(is_equal_approx(hero.critical_chance(), 0.15), "Explosion tree grants its own crit chance")
	var group: Node3D = room.crypt.get_node("Enemies")
	var first: CharacterBody3D = group.get_child(0)
	var second: CharacterBody3D = group.get_child(1)
	var third: CharacterBody3D = group.get_child(2)
	first.position = Vector3(0, 0, 7)
	second.position = Vector3(0, 0, 3.5)
	third.position = Vector3(0, 0, 1.5)
	first.wound(500, Vector3.FORWARD, false, true)
	await _walk([], 5)
	_check(room.kills == 2 and third.health == 27, "Crit blast chains once to the next enemy")
	third.wound(500, Vector3.BACK)
	group.get_child(1).wound(500, Vector3.BACK)
	_check(room.kills == 4 and player.effects.bursts.size() == 1, "Every fourth death triggers the fuse")
	await _dispose()
