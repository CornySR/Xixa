extends "res://tests/descent.gd"

const Profile := preload("res://scripts/progression/profile.gd")
const Home := preload("res://scripts/progression/haven_data.gd")
const Stations := preload("res://scripts/haven/stations.gd")
const Place := Stations.Place
const Run := preload("res://scripts/crypt/run.gd")
const Enemy := preload("res://scripts/crypt/skeleton.gd")

var hub: Control
var guide: Control
var home: Home


func _run() -> void:
	_economy()
	_persistence()
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	var path := "user://haven-test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	main.profile.path = path + ".json"
	main.checkpoint.path = path + "-checkpoint.json"
	root.add_child(main)
	await process_frame
	home = main.profile.haven
	await _tap(KEY_H)
	await _bind_haven()
	_check(main.haven and not main.room and not main.menu.visible, "Menu shortcut enters Haven")
	await _tour()
	if failures == 0:
		await _expedition()
	if failures == 0:
		await _stations()
	if failures == 0:
		await _travel()
	if is_instance_valid(main.room):
		main.room._leave()
	if is_instance_valid(main.haven):
		main._leave_haven()
	await process_frame
	OS.delay_msec(100)
	for file in [main.profile.path, main.checkpoint.path]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	print("Haven: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _economy() -> void:
	var supplies := Home.new()
	var book := Profile.Armory.new()
	_check(Home.BESTIARY.size() == Enemy.TYPES.size(), "Full bestiary")
	for kind in Home.BESTIARY:
		_check(Enemy.TYPES.has(kind), "Real monster " + kind)
	for i in 4:
		_check(not supplies.trade(i), "No overdraft")
	_check(not supplies.brew(0) and not supplies.equip(0), "No free supplies")
	_check(not supplies.forge(book, "rifling") and book.grades.is_empty(), "Forge requires resources")
	supplies.record("regent", 12)
	_check(supplies.coins == 10 and supplies.iron == 1 and supplies.herbs == 1, "Regent and material drops")
	for i in 4:
		_check(supplies.trade(i), "Trade in both directions")
	_check(supplies.coins == 6 and supplies.iron == 1 and supplies.herbs == 1, "No infinite trade profit")
	supplies.coins = 4000
	supplies.iron = 4000
	supplies.herbs = 4000
	for id in book.MODS:
		if id in book.UNIQUE:
			_check(not supplies.forge(book, id), "Signature weapons stay exclusive")
			continue
		for rank in 4:
			var before := Vector2i(supplies.coins, supplies.iron)
			_check(supplies.forge(book, id) and book.grades[id] == rank, "Craft and upgrade " + id)
			_check(before - Vector2i(supplies.coins, supplies.iron) == Home.forge_cost(rank), "Forge quote and cost")
			if rank == 0:
				book.install(1, book.slot_of(id), id)
			_check(book.builds[1][id] == book.magnitude(id, rank), "Installed blueprint updates")
		var saved := supplies.snapshot()
		_check(not supplies.forge(book, id) and supplies.snapshot() == saved, "Cap without charge")
	for index in 3:
		for n in Home.LIMIT:
			_check(supplies.brew(index), "Brew within storage limit")
		var before := supplies.herbs
		_check(not supplies.brew(index) and before == supplies.herbs, "Respect storage limit")
		_check(supplies.equip(index) and supplies.belt == index, "Select a flask")
	for invalid in [-1, 100]:
		_check(not supplies.equip(invalid) and not supplies.brew(invalid) and not supplies.trade(invalid), "Reject bad index")
	_check(not supplies.forge(book, "unknown"), "Reject bad blueprint")


func _persistence() -> void:
	var sample := Profile.new()
	sample.armory.collect("rifling", 3)
	sample.keys.complete(0, 1, 12345)
	var old := {"version": 3, "autosave": true, "xp": 80, "souls": 0, "chosen": ["focus"],
			"records": sample.keys.records.slice(0, 3), "armory": sample.armory.snapshot()}
	var data := sample._decode(JSON.stringify(old))
	_check(data.keys.available(0) == 4 and data.haven.token == 0 and data.haven.coins == 0, "Migrate v3 records")
	_check(data.character.has("focus") and data.armory.grades.rifling == 3 and data.autosave, "Migrate previous character")
	old.version = 4
	_check(sample._decode(JSON.stringify(old)).is_empty(), "Haven required in v4")
	for pair in [["coins", -1], ["iron", 1.1], ["herbs", true], ["belt", 3], ["stock", [1, 0]],
			["stock", [10, 0, 0]], ["token", 3], ["deepest", -2], ["slain", {"ghost": 5}],
			["slain", {"guard": -1}], ["slain", {"guard": 0.1}]]:
		old.haven = sample.haven.snapshot()
		old.haven[pair[0]] = pair[1]
		_check(sample._decode(JSON.stringify(old)).is_empty(), "Bad field " + pair[0])
	sample.haven.clear_floor(11, false)
	_check(not sample.haven.arrive() and sample.haven.deepest == 11, "Only crypt grants waymark")
	sample.haven.clear_floor(1, true)
	_check(sample.haven.arrive() and not sample.haven.arrive() and sample.haven.deepest == 11, "Return once")


func _bind_haven() -> void:
	hub = main.haven
	guide = hub.guide
	await _walk([], 4)


func _face(point: Vector3) -> void:
	var delta: Vector3 = point - hub.hero.position
	var yaw := atan2(-delta.x, -delta.z)
	var event := InputEventMouseMotion.new()
	event.screen_relative = Vector2(wrapf(hub.hero.rotation.y - yaw, -PI, PI), 0) / 0.0026
	event.relative = event.screen_relative
	root.push_input(event, true)


func _approach(point: Vector3, radius := 0.22) -> void:
	for step in 90:
		if hub.hero.position.distance_to(point) < radius:
			break
		_face(point)
		await _walk([KEY_W], 3)
	await _walk([], 2)


func _tour() -> void:
	for place in [Place.TROPHIES, Place.FORGE, Place.CHEST, Place.LAB, Place.ARMORY, Place.MARKET, Place.BOOK, Place.GATE]:
		var point: Vector3 = Stations.SPOTS[place]
		if point.x:
			await _approach(Vector3(0, 0, point.z))
		_face(point)
		await _approach(point, 2.45)
		_check(guide.nearby == place, "Walk to " + Stations.NAMES[place])
		var before: Vector3 = hub.hero.position
		await _tap(KEY_E)
		await _walk([KEY_W], 4)
		_check(before.is_equal_approx(hub.hero.position), "Station prevents movement")
		if place == Place.ARMORY:
			_check(main.workshop.visible and paused, "Waffenkammer opens Arsenal")
		else:
			_check(guide.browsing and guide.place == place, "Use station " + Stations.NAMES[place])
		await _tap(KEY_ESCAPE)
		_check(not paused and not hub.external and not guide.browsing, "Return to hall")
		if place == Place.GATE:
			break
		if point.x:
			await _approach(Vector3(0, 0, point.z))
	await _walk([KEY_W], 38)
	_check(hub.hero.position.z > -8, "Portal collision")
	_check(not FileAccess.file_exists(main.profile.path), "No automatic save without opt-in")
	print("Haven tour: walked to all eight locations")


func _expedition() -> void:
	await _tap(KEY_E)
	await _tap(KEY_ENTER)
	_bind_room()
	_check(main.haven == null and room.run.entry == Run.Layout.CRYPT, "Depart for crypt")
	await _walk([], 4)
	await _play_through()
	_check(home.token == 1 and home.deepest == 1 and home.coins == 16 and home.iron == 5 and home.herbs == 4, "Crypt rewards")
	_check(home.slain.size() == 6 and home.slain.guard == 7, "Bestiary counts normal kills")
	_check(not FileAccess.file_exists(main.profile.path), "Run stays in memory")
	await _tap(KEY_H)
	await _bind_haven()
	_check(home.token == 2 and guide.awards()[0] and not paused, "Waymark displayed in Haven")
	await _tap(KEY_TAB)
	_check(guide.browsing and guide.place == -1, "Open guide")
	await _click(guide.save)
	_check(main.profile.autosave and FileAccess.file_exists(main.profile.path), "Enable autosave in Haven")


func _stations() -> void:
	await _click(guide.tabs[Place.FORGE])
	await _click(guide.forward)
	_check(guide.page == 1 and guide.selected == 6, "Second page")
	await _click(guide.previous)
	for n in 6:
		if not main.profile.armory.grades.has(guide.items[n]):
			await _click(guide.rows[n])
			break
	var picked: String = guide.items[guide.selected]
	_check(home.coins == 16 and not guide.action.disabled, "Selection does not spend")
	await _click(guide.action)
	_check(main.profile.armory.grades.get(picked) == 0 and home.coins == 12 and home.iron == 3, "Forge a missing item")
	await _click(guide.back)
	await _click(guide.tabs[Place.MARKET])
	await _click(guide.rows[1])
	await _click(guide.action)
	_check(home.herbs == 5 and home.coins == 9, "Buy a herb")
	await _click(guide.back)
	await _click(guide.tabs[Place.LAB])
	await _click(guide.action)
	_check(home.stock == [1, 0, 0] and home.herbs == 3, "Brew healing potion")
	await _click(guide.back)
	await _click(guide.tabs[Place.CHEST])
	_check(guide.action.disabled and home.belt == 0, "First potion auto-equipped")
	await _click(guide.back)
	await _click(guide.tabs[Place.BOOK])
	_check(guide.items.size() == 35 and guide._entry(0)[0] == "Skelettwächter", "Visible bestiary entry")
	await _click(guide.forward)
	await _click(guide.forward)
	await _click(guide.forward)
	await _click(guide.forward)
	await _click(guide.forward)
	_check(guide.page == 5 and not guide.rows[5].visible and guide._entry(34)[0] == "Unbekannt", "Hidden species")
	await _click(guide.back)
	await _click(guide.tabs[Place.TROPHIES])
	_check(guide._entry(0)[2].contains("Kupfersteg"), "Lore after extraction")
	await _tap(KEY_T)
	await _tap(KEY_K)
	_check(main.talents.visible and not main.key_menu.visible, "Do not nest menus")
	await _tap(KEY_ESCAPE)
	_check(guide.browsing and guide.place == Place.TROPHIES and not paused, "Restore station")
	var restored := Profile.new()
	restored.path = main.profile.path
	restored.open()
	_check(restored.haven.snapshot() == home.snapshot() and restored.armory.grades.has(picked), "Saved supplies and upgrade")


func _travel() -> void:
	await _click(guide.back)
	await _click(guide.tabs[Place.GATE])
	await _click(guide.rows[4])
	_check(main.key_menu.visible and hub.external, "Open keys from gate")
	await _tap(KEY_ESCAPE)
	_check(guide.browsing and not hub.external and guide.rows[4].has_focus(), "Return to portal")
	await _click(guide.rows[2])
	_bind_room()
	_check(room.run.entry == Run.Layout.FOUNDRY and not paused, "Travel to foundry")
	await _tap(KEY_Q)
	_check(home.stock[0] == 1 and not player.used_flask, "Never waste a healing draught")
	player.take_damage(55)
	await _tap(KEY_Q)
	_check(player.health == 90 and player.used_flask and home.stock[0] == 0, "Drink in battle")
	var restored := Profile.new()
	restored.path = main.profile.path
	restored.open()
	_check(restored.haven.stock[0] == 0, "No consumed potion after reload")
	home.herbs = 10
	home.brew(1)
	home.brew(2)
	await _tap(KEY_Q)
	_check(home.stock[1] == 1, "One potion per room")
	await _tap(KEY_ESCAPE)
	await process_frame
	await _click(room.actions.get_node("Save"))
	await _click(room.actions.get_node("Haven"))
	await _bind_haven()
	await _tap(KEY_TAB)
	await _click(guide.tabs[Place.GATE])
	_check(guide.items.size() == 9, "Show saved room")
	await _click(guide.rows[5])
	_bind_room()
	_check(room.run.entry == Run.Layout.FOUNDRY and not player.used_flask, "Continue saved descent")
	await _tap(KEY_Q)
	player.take_damage(10)
	_check(player.health == 96 and home.stock[1] == 0, "Stone skin absorbs six damage")
	await _tap(KEY_ESCAPE)
	var frozen: float = player.stone_time
	await _walk([], 6)
	_check(frozen == player.stone_time, "Potion timer pauses")
	await _tap(KEY_H)
	await _bind_haven()
	await _tap(KEY_TAB)
	await _click(guide.tabs[Place.CHEST])
	await _click(guide.rows[2])
	await _click(guide.action)
	_check(home.belt == 2, "Switch flask")
	await _tap(KEY_K)
	await _click(main.key_menu.start)
	_bind_room()
	_check(room.run.key_level == 1, "Haven to key run")
	await _tap(KEY_Q)
	var weapon: int = player.weapon
	var base: float = player.arsenal.interval(weapon, player.armory.builds[weapon], false)
	player._shoot()
	_check(player.fire_time > 0 and is_equal_approx(player.cooldown, base * 0.75), "Fire breath speeds shots")
	for enemy in room.crypt.get_node("Enemies").get_children():
		enemy.set_physics_process(false)
	await _walk([], 730)
	_check(player.fire_time == 0, "Fire breath expires")
	await _tap(KEY_ESCAPE)
	await _tap(KEY_H)
	await _bind_haven()
	_check(main.checkpoint.read().entry == Run.Layout.FOUNDRY, "Haven and key preserve checkpoint")
	await _tap(KEY_ESCAPE)
	await _click(guide.main)
	_check(main.haven == null and main.menu.visible and not paused, "Return to main menu")
