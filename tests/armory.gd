extends "res://tests/descent.gd"

const Armory := preload("res://scripts/progression/armory.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const Profile := preload("res://scripts/progression/profile.gd")
const Run := preload("res://scripts/crypt/run.gd")
const Weapon := Arsenal.Weapon

var path := "user://test-armory-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]


func _run() -> void:
	_catalog()
	_loot()
	_profile()
	await _controls()
	await _magazine()
	await _shotgun()
	await _other_guns()
	await _bonuses()
	OS.delay_msec(100)
	print("Armory: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _catalog() -> void:
	var book := Armory.new()
	_check(not book.install(1, 0, "rifling"), "Cannot mount uncollected blueprint")
	for id in Armory.MODS:
		var unique := Armory.UNIQUE.find(id)
		var slot := Armory.slot_of(id)
		for rank in range(4 if unique > 0 else 0, 7 if unique > 0 else 4):
			_check(book.collect(id, rank) and not book.describe(id).is_empty(), "Unlock and describe " + id)
			_check(not book.collect(id, rank), "No duplicate " + id)
			_check(book.install(maxi(1, unique), slot, id), "Mount compatible blueprint " + id)
			_check(book.builds[maxi(1, unique)][id] == Armory.magnitude(id, rank), "Apply rank " + id)
		_check(not book.install(0, slot, id), "No melee upgrades")
		_check(not book.install(1, (slot + 1) % 5, id), "Reject incompatible slot")
	_check(not book.install(2, 4, "breath"), "Unique shotgun stays on shotgun")
	_check(not book.collect("rifling", 2) and book.grades.rifling == 3, "Never downgrade")
	_check(book.install(2, 0, "rifling") and book.install(1, 0, "rifling"), "Share unlocked designs")
	_check(book.install(1, 0, "") and book.builds[2].rifling == 20, "Loadouts remain independent")


func _loot() -> void:
	var counts := [0, 0, 0, 0, 0, 0, 0]
	for roll in 10000:
		counts[Armory.draw_grade(12, false, roll)] += 1
	_check(counts == [2920, 3300, 2160, 1156, 304, 120, 40], "Exact grade distribution on floor 12")
	_check(Armory.draw_grade(5, true, 0) == 4 and Armory.draw_grade(6, true, 0) == 5, "Mythic gate")
	_check(Armory.draw_grade(11, true, 0) == 5 and Armory.draw_grade(12, true, 0) == 6, "Ancient gate")
	var deterministic := true
	var pool := {}
	for world in 1000:
		var book := Armory.new()
		var result := book.loot(world, 1, 3, false)
		var repeat := Armory.new()
		if result == "" or repeat.loot(world, 1, 3, false) != result or book.grades != repeat.grades:
			deterministic = false
		pool[result] = true
	_check(deterministic and pool.size() == Armory.MODS.size(), "Guaranteed early loot, repeatable across 1,000 seeds")
	var campaign := Armory.new()
	_check(campaign.loot(20, 3, 5, true) == "breath" and campaign.grades.breath == 4, "Boss guarantee")
	for floor_number in [6, 9, 12]:
		_check(campaign.loot(20, floor_number, 1, true) != "", "More regent rewards")
	var full_set := Armory.new()
	for gun in range(1, 5):
		full_set.collect(Armory.UNIQUE[gun], 4)
	_check(full_set.loot(20, 3, 1, true) == "", "No repeats or early mythics")
	var upgrade := full_set.loot(20, 6, 1, true)
	_check(full_set.grades.get(upgrade) == 5, "Regent promotes a completed set")


func _profile() -> void:
	var store := Profile.new()
	store.path = path
	var old := {"version":1, "xp":125, "chosen":["focus"], "souls":0, "autosave":false}
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	store.open()
	_check(store.character.has("focus") and store.armory.grades.is_empty(), "Legacy profile gains empty armory")
	store.armory.collect("breath", 5)
	store.armory.install(1, 4, "breath")
	_check(FileAccess.get_file_as_string(path) == JSON.stringify(old), "No write before opt-in")
	_check(store.toggle(), "Save current version after opting in")
	store.armory.collect("vent", 2)
	store.armory.install(4, 0, "vent")
	store.flush()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var valid := store._decode(JSON.stringify(data))
	_check(data.version == Profile.VERSION and valid.character.xp == 125 and valid.armory.builds[1].breath == 4,
			"Persist hero and mythic shotgun")
	_check(valid.armory.builds[4].vent == 16 and valid.armory.fresh.is_empty(), "Save loadout on change")
	for bad in [{"breath": 1}, {"breath": 5.2}, {"breath": 7}, {"unknown": 2}, {"ice": 0}]:
		var broken := data.duplicate(true)
		broken.armory.grades = bad
		_check(store._decode(JSON.stringify(broken)).is_empty(), "Reject invalid rank or missing blueprint")
	for bad in [null, [], [1,2,3,4,5], ["vent", "", "", "", "breath"]]:
		var broken := data.duplicate(true)
		broken.armory.equipped[1] = bad
		_check(store._decode(JSON.stringify(broken)).is_empty(), "Reject invalid or incompatible loadout")
	DirAccess.remove_absolute(path)


func _start() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	main.profile.path = path
	main.checkpoint.path = path + ".run"
	root.add_child(main)
	await process_frame


func _controls() -> void:
	await _start()
	var panel: Control = main.workshop
	var book: Armory = main.profile.armory
	await _click(main.menu.get_node("Options/Armory"))
	_check(panel.visible and paused, "Open armory in main menu")
	await _click(panel.choices[0])
	_check(book.equipped[1][0] == "", "Locked mod is preview only")
	await _tap(KEY_ESCAPE)
	_check(not paused and main.menu.get_node("Options/Armory").has_focus(), "Return to menu")
	var run := Run.new()
	run.world_seed = 20
	main._start_descent(run)
	_bind_room()
	await _walk([], 4)
	await _play_through()
	_check(not book.fresh.is_empty() and not FileAccess.file_exists(path), "Real kills grant loot without disk writes")
	var found: String = book.fresh.back()
	await _tap(KEY_I)
	_check(panel.visible and paused and found in panel.options, "First page shows the new blueprint")
	var gun: int = panel.gun
	var slot: int = panel.slot
	await _click(panel.choices[panel.options.find(found)])
	_check(book.equipped[gun][slot] == found and not found in book.fresh, "Equip real drop")
	await _tap(KEY_5)
	_check(panel.gun == 4 and room.run.depth == 1, "Number selects gun without advancing portal")
	await _tap(KEY_I)
	_check(paused and room.blessings.visible, "Return to blessings")
	await _tap(KEY_1)
	_bind_room()
	_check(not paused and player.armory.equipped[gun][slot] == found, "Carry loadout to next floor")
	book.collect("rifling", 3)
	await _tap(KEY_I)
	await _tap(KEY_3)
	await _click(panel.slots[0])
	await _tap(KEY_RIGHT)
	await _tap(KEY_ENTER)
	_check(paused and book.builds[2].rifling == 20, "Keyboard navigation and install")
	await _tap(KEY_ENTER)
	_check(book.builds[2].rifling == 0, "Unequip with keyboard")
	await _click(panel.save_button)
	_check(main.profile.autosave, "Opt into autosave in workshop")
	await _click(panel.back)
	_check(not paused and not panel.visible, "Resume from direct shortcut")
	await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Armory"))
	await _tap(KEY_ESCAPE)
	_check(paused and room.actions.get_node("Armory").has_focus(), "Return to pause")
	await _tap(KEY_ESCAPE)
	player.take_damage(999)
	await _click(room.actions.get_node("Retry"))
	_bind_room()
	_check(player.armory.grades.rifling == 3, "Keep blueprints after defeat")
	await _dispose()
	DirAccess.remove_absolute(path)


func _setup(gun: int, ids: Array) -> void:
	await _start()
	var book: Armory = main.profile.armory
	for id in ids:
		book.collect(id, 4 if id in Armory.UNIQUE else 3)
		_check(book.install(gun, Armory.slot_of(id), id), "Combat setup " + id)
	var run := Run.new()
	run.world_seed = 20
	run.slot = gun
	main._start_descent(run)
	_bind_room()
	for foe in room.crypt.get_node("Enemies").get_children():
		foe.set_physics_process(false)
	await _walk([], 4)


func _dispose() -> void:
	room._leave()
	main.queue_free()
	await process_frame


func _magazine() -> void:
	await _setup(Weapon.SHOTGUN, ["drum"])
	_check(player.loaded == 4 and player.reserve == 8, "Fill upgraded magazine from existing reserves")
	await _tap(KEY_I)
	await _click(main.workshop.slots[1])
	await _click(main.workshop.choices[0])
	await _tap(KEY_I)
	_check(player.loaded == 2 and player.reserve == 10, "Return extra shells to reserve when shrinking")
	player.armory.install(1, 1, "drum")
	player.refresh_mods()
	_check(player.loaded == 2 and player.reserve == 10, "Remount gives no free reload")
	await _tap(KEY_R)
	await _walk([], 60)
	_check(player.loaded == 4 and player.reserve == 8, "Reload up to new limit")
	player.armory.collect("clip", 3)
	_check(player.armory.install(1, 1, "clip"), "Switch to quick release")
	player.refresh_mods()
	_check(is_equal_approx(player.reload_duration, 0.66), "Fast magazine")
	await _dispose()


func _shotgun() -> void:
	await _setup(Weapon.SHOTGUN, ["breath", "vampire"])
	var group := room.crypt.get_node("Enemies") as Node3D
	var first := group.get_child(0) as CharacterBody3D
	var near := group.get_child(1) as CharacterBody3D
	first.position = Vector3(0, 0, 8)
	first.health = 190
	near.position = Vector3(3, 0, 7)
	await _walk([], 2)
	player.health = 65
	player._shoot()
	_check(first.health == 1 and is_equal_approx(player.reload_duration, 0.704), "14 pellets with +35 percent and quick reload")
	player._shoot()
	_check(room.kills == 1 and near.health == 34 and player.health == 70, "Shards hit a neighbor and direct kill heals")
	await _dispose()


func _other_guns() -> void:
	await _setup(Weapon.RIVETER, ["fork", "storm", "ice", "vent"])
	var group := room.crypt.get_node("Enemies") as Node3D
	var front := group.get_child(0) as CharacterBody3D
	var neighbor := group.get_child(1) as CharacterBody3D
	front.health = 300
	neighbor.health = 300
	front.position = Vector3(0, 0, 7)
	neighbor.position = Vector3(2, 0, 7)
	await _walk([], 2)
	for hit in 3:
		player._shoot()
	_check(neighbor.health == 268 and front.frost_factor == 0.5, "Third rivet arcs and ammo slows")
	player._shoot()
	_check(neighbor.health == 216 and is_equal_approx(player.cooldown, 0.08), "Fourth hit arcs from core and vents reduce delay")
	await _dispose()
	await _setup(Weapon.LANCE, ["needle"])
	group = room.crypt.get_node("Enemies")
	front = group.get_child(0)
	neighbor = group.get_child(1)
	front.position = Vector3(0, 0, 7)
	neighbor.position = Vector3(0, 0, 4)
	neighbor.health = 300
	await _walk([], 2)
	player._shoot()
	_check(neighbor.health == 138, "Second pierced enemy takes 45 percent more damage")
	await _dispose()
	await _setup(Weapon.LAUNCHER, ["sun"])
	front = room.crypt.get_node("Enemies").get_child(0)
	front.position = Vector3(0, 0, 6)
	front.health = 500
	await _walk([], 2)
	player._shoot()
	player.armory.install(4, 4, "")
	player.equip(Weapon.SHOTGUN)
	await _walk([], 18)
	var hp: int = front.health
	_check(hp < 500 and player.effects.delayed.size() == 1, "Ember retains its launch build")
	await _walk([], 23)
	_check(front.health == hp - 55 and player.effects.delayed.is_empty(), "Second explosion after switching weapons")
	await _dispose()


func _bonuses() -> void:
	await _setup(Weapon.LANCE, ["scope", "finale", "titan"])
	var target: CharacterBody3D = room.crypt.get_node("Enemies").get_child(0)
	target.health = 1000
	target.position = Vector3(0, 0, 2)
	target.kind = "regent"
	await _walk([], 2)
	player.loaded = 1
	player._shoot()
	_check(target.health == 647, "Long range, last charge, regent bonus")
	await _dispose()
	await _setup(Weapon.SHOTGUN, ["hollow", "rifling"])
	target = room.crypt.get_node("Enemies").get_child(0)
	target.position = Vector3(0, 0, 8)
	target.health = 500
	await _walk([], 2)
	player._shoot()
	_check(target.health == 284, "Short range and heavy barrel")
	player.armory.collect("razor", 3)
	player.armory.install(1, 2, "razor")
	var loadout: Dictionary = player.armory.builds[1]
	var crit_rng: RandomNumberGenerator = player.effects.rng
	crit_rng.seed = 20
	for i in 100:
		var state := crit_rng.state
		if crit_rng.randf() < 0.15:
			crit_rng.state = state
			break
	player.effects.strike(target, 10, Vector3.FORWARD, false, false, loadout)
	_check(target.health == 269, "Razor rolls a critical hit without any talent")
	await _dispose()
