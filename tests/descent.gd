extends "res://tests/game_test.gd"

var main: Node
var room: Control
var player: CharacterBody3D


func _run() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	main = scene.instantiate()
	main.profile.path = ""
	root.add_child(main)
	await process_frame
	var menu: Control = main.menu
	var start: Button = menu.get_node("Options/Start")
	var help: Button = menu.get_node("Options/Controls")
	_check(start.has_focus(), "Start should have focus")
	await _tap(KEY_DOWN)
	_check(help.has_focus(), "Focus should follow the arrow key")
	await _tap(KEY_ENTER)
	_check(menu.get_node("Help/Back").has_focus(), "Help should focus Back")
	await _tap(KEY_ESCAPE)
	_check(help.has_focus(), "Escape should return to controls")
	await _tap(KEY_UP)
	await _tap(KEY_ENTER)
	_bind_room()
	_check(not menu.visible and room.kills == 0, "Enter should start the crypt")
	await _test_controls()
	await _test_weapons()
	await _test_defeat()
	await _click(room.actions.get_node("Retry"))
	_bind_room()
	_check(player.health == 100 and room.kills == 0 and not paused, "Retry should restore the level")
	await _play_through()
	await _tap(KEY_ESCAPE)
	await process_frame
	_check(menu.visible and start.has_focus(), "Escape from results should restore the menu")
	await _click(help)
	_check(menu.get_node("Help").visible, "Mouse should open controls")
	await _click(menu.get_node("Help/Back"))
	_check(help.visible, "Mouse should return from help")
	await _click(start)
	_bind_room()
	_check(room.kills == 0, "Mouse should start a new descent")
	await _shoot_through()
	await _click(room.actions.get_node("Retry"))
	_bind_room()
	await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Menu"))
	await process_frame
	_check(main.room == null and not paused, "Leaving from pause should free the crypt")
	OS.delay_msec(100)
	print("Descent: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _bind_room() -> void:
	room = main.room
	player = room.knight


func _aim(yaw: float, pitch: float) -> void:
	var event := InputEventMouseMotion.new()
	event.screen_relative = Vector2(wrapf(player.rotation.y - yaw, -PI, PI),
			player.camera.rotation.x - pitch) / 0.0026
	event.relative = event.screen_relative
	root.push_input(event, true)


func _mouse(button: MouseButton, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _test_controls() -> void:
	await _walk([], 4)
	_aim(0.35, -0.15)
	_check(absf(player.rotation.y - 0.35) < 0.01, "Mouse should turn the player")
	_check(absf(player.camera.rotation.x + 0.15) < 0.01, "Mouse should tilt the view")
	_aim(0, 0)
	await _tap(KEY_ESCAPE)
	var frozen: Vector3 = room.crypt.get_node("Enemies").get_child(0).position
	await _walk([KEY_W], 12)
	_check(paused and room.get_node("Overlay").visible, "Escape should pause")
	_check(room.crypt.get_node("Enemies").get_child(0).position == frozen, "Pause should freeze enemies")
	await _tap(KEY_ESCAPE)
	_check(not paused, "Escape should resume")
	var z := player.position.z
	await _walk([KEY_W], 10)
	var walked := z - player.position.z
	await _walk([KEY_S, KEY_SHIFT], 10)
	_check(walked > 0.7 and player.position.z > z + 0.25, "Running should be faster than walking")
	await _walk([KEY_SPACE], 8)
	_check(player.position.y > 0.4, "Space should jump")
	await _walk([], 40)
	_check(player.is_on_floor(), "Player should land")
	await _walk([KEY_S], 48)
	_check(player.position.z > 11 and player.position.z < 11.7, "Rear wall should block")


func _test_weapons() -> void:
	var enemy: CharacterBody3D = room.crypt.get_node("Enemies").get_child(0)
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _walk([], 2)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(player.loaded == 1 and player.recoil > 0, "One click should fire one shell")
	_check(not is_instance_valid(enemy) or enemy.health < 72, "Aimed shot should damage the guard")
	await _walk([], 32)
	await _tap(KEY_R)
	_check(player.reload_time > 0, "R should begin a reload")
	await _walk([], 55)
	_check(player.loaded == 2 and player.reload_time == 0, "Manual reload should fill both barrels")
	_mouse(MOUSE_BUTTON_WHEEL_UP, true)
	_mouse(MOUSE_BUTTON_WHEEL_UP, false)
	_check(player.weapon == player.Weapon.AXE, "Wheel should select the axe")
	await _tap(KEY_2)
	_check(player.weapon == player.Weapon.SHOTGUN, "Key 2 should select shotgun")
	await _tap(KEY_1)
	_check(player.weapon == player.Weapon.AXE, "Key 1 should select axe")
	# Approach the tonic before the first volley, with an undamaged player.
	await _tap(KEY_ESCAPE)
	await _click(room.actions.get_node("Retry"))
	_bind_room()
	await _walk([], 4)
	var count: int = room.supplies.size()
	await _go_to(Vector3(-6, 0, 6))
	_check(player.health == 100 and room.supplies.size() == count, "Do not waste a tonic at full health")
	player.take_damage(35)
	await _walk([], 3)
	_check(player.health == 100 and room.supplies.size() == count - 1, "Tonic should heal once")


func _test_defeat() -> void:
	for tick in 1200:
		if room.finished:
			break
		await physics_frame
	_check(player.health == 0 and paused and room.finished, "Unopposed guards should defeat the player")
	if not room.finished:
		print("Defeat failed, HP ", player.health)
		quit(1)


func _play_through() -> void:
	# Fight using normal input, without modifying positions, health or damage.
	await _tap(KEY_1)
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fight(false)
	_mouse(MOUSE_BUTTON_LEFT, false)
	print("Axe run: ", room.kills, " enemies, HP ", player.health)
	_check(room.kills == 16, "All enemies should be reachable with melee")
	_check(room.crypt.get_node("Remains").get_child_count() >= 64, "Enemies should leave blood and fragments")
	_check(room.crypt.portal.modulate == Color.WHITE, "Last kill should open the portal")
	await _exit_crypt()


func _isolate_targets() -> void:
	# Keep the new flanking pack clear of controlled splash and chain tests.
	for enemy in room.crypt.get_node("Enemies").get_children():
		enemy.set_physics_process(false)
		if enemy.get_index() >= 8:
			enemy.position = Vector3(-5.25 + 1.5 * (enemy.get_index() - 8), 0, -11.8)


func _shoot_through() -> void:
	await _go_to(Vector3(6, 0, 6))
	_check(player.barrage_time > 7, "Walking over shells grants eight seconds of uninterrupted fire")
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fight(true)
	_mouse(MOUSE_BUTTON_LEFT, false)
	print("Shotgun run: ", room.kills, " enemies, HP ", player.health)
	_check(player.weapon == player.Weapon.SHOTGUN, "Keep using the shotgun through the last kill")
	_check(room.kills == 16, "Shotgun should clear the crypt")
	await _exit_crypt()


func _fight(ranged: bool) -> void:
	var preferred: int = player.weapon
	for step in 480:
		if room.finished or room.hazards.cleared:
			break
		var nearest := INF
		var target := Vector3.ZERO
		var visible := false
		for enemy in room.crypt.get_node("Enemies").get_children():
			if enemy.health <= 0:
				continue
			var distance := player.position.distance_to(enemy.position)
			var clear: bool = enemy._visible()
			if (clear and not visible) or (clear == visible and distance < nearest):
				target = enemy.position
				nearest = distance
				visible = clear
		if not visible:
			# Walk around a pillar instead of firing into it at point-blank range.
			var grid: AStarGrid2D = room.crypt.paths
			var start := Vector2i((Vector2(player.position.x, player.position.z) * 2).round())
			var end := Vector2i((Vector2(target.x, target.z) * 2).round())
			var path := grid.get_point_path(start, end, true)
			if path.size() > 2:
				target = Vector3(path[2].x, 0, path[2].y)
		if preferred == player.Weapon.LAUNCHER:
			_rotate_guns(preferred, nearest)
		var direction := player.position.direction_to(target)
		_aim(atan2(-direction.x, -direction.z), -atan2(0.48, nearest))
		var approach := 3.2 if ranged and player.weapon == player.Weapon.SHOTGUN else 1.9
		await _walk([KEY_W] if nearest > approach or not visible else [], 5)


func _rotate_guns(preferred: int, distance: float) -> void:
	# Play the same way a person can using the resource gauges and number keys.
	if player.equip_time > 0:
		return
	var current: int = player.weapon
	var next := current
	if current in player.Arsenal.CHARGED and player.loaded == 0:
		next = player.Weapon.SHOTGUN if distance < 4.5 else player.Weapon.RIVETER
	elif current != preferred and preferred in player.Arsenal.CHARGED and player.arsenal.rounds[preferred] >= 2:
		next = preferred
	elif current == player.Weapon.RIVETER and player.arsenal.heat >= 0.9:
		next = player.Weapon.SHOTGUN
	elif current == player.Weapon.SHOTGUN and player.arsenal.heat < 0.2 and distance > 4.5:
		next = player.Weapon.RIVETER
	if next != current:
		var key: Key = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5][next]
		_key(key, true)
		_key(key, false)


func _exit_crypt() -> void:
	if room.kills != room.total:
		print("Position: ", player.position)
		for enemy in room.crypt.get_node("Enemies").get_children():
			print("Remaining guard: ", enemy.position)
		quit(1)
		return
	await _go_to(room.crypt.exit_point)
	_check(room.finished and paused and player.health > 0, "Portal should complete the level")


func _go_to(point: Vector3) -> void:
	var grid: AStarGrid2D = room.crypt.paths
	var goal := Vector2i((Vector2(point.x, point.z) * 2).round())
	for step in 140:
		if room.finished or player.position.distance_to(point) < 0.45:
			break
		var destination := point
		if point == room.crypt.exit_point:
			var start := Vector2i((Vector2(player.position.x, player.position.z) * 2).round())
			var path := grid.get_point_path(start, goal, true)
			if path.size() > 2:
				destination = Vector3(path[2].x, 0, path[2].y)
		var direction := player.position.direction_to(destination)
		_aim(atan2(-direction.x, -direction.z), 0.0)
		await _walk([KEY_W], 4)
