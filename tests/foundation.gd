extends SceneTree

# Run with --headless --fixed-fps 60 --script res://tests/foundation.gd.
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)
	await process_frame


func _click(button: Button) -> void:
	var center := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = center
	root.push_input(motion, true)
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = center
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click, true)
	await process_frame


func _walk(keys: Array, ticks: int) -> void:
	for code in keys:
		_key(code, true)
	for tick in ticks:
		await physics_frame
	for code in keys:
		_key(code, false)


func _run() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	var menu: Control = main.get_node("MenuLayer/MainMenu")
	var start: Button = menu.get_node("Options/Start")
	var explore: Button = menu.get_node("Options/Explore")
	var controls: Button = menu.get_node("Options/Controls")
	_check(start.has_focus(), "Start should have initial focus")
	await _tap(KEY_DOWN)
	_check(explore.has_focus(), "Exploration should follow the arena")
	await _tap(KEY_DOWN)
	_check(controls.has_focus(), "Arrow down should focus controls")
	await _tap(KEY_ENTER)
	_check(menu.get_node("Help/Back").has_focus(), "Help should focus Back")
	await _tap(KEY_ESCAPE)
	_check(controls.has_focus(), "Escape should return to controls")
	await _tap(KEY_UP)
	await _tap(KEY_ENTER)
	if not main.room:
		push_error("Enter did not open the room")
		quit(1)
		return
	_check(not menu.visible, "Menu should be hidden in the room")
	await _check_room(main.room)

	await _tap(KEY_ESCAPE)
	await process_frame
	_check(main.room == null and menu.visible and start.has_focus(), "Escape should end the visit")
	await _click(controls)
	_check(menu.get_node("Help").visible, "Mouse should open controls")
	await _click(menu.get_node("Help/Back"))
	_check(controls.visible, "Mouse should return from help")
	await _click(explore)
	if not main.room:
		push_error("Mouse did not open the room")
		quit(1)
		return
	_check(main.room.activated == 0, "New visits should reset the seals")
	await _click(main.room.get_node("HUD/Menu"))
	await process_frame
	_check(main.room == null and menu.visible, "Clicking the HUD should return to the menu")
	print("Foundation: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_room(room: Node2D) -> void:
	var player: CharacterBody2D = room.get_node("Objects/Player")
	var camera: Camera2D = player.get_node("Camera2D")
	var brazier: StaticBody2D = room.get_node("Objects/NorthEast")
	var objective: Label = room.get_node("HUD/Objective")
	await physics_frame
	var spawn := player.position
	var initial_center := camera.get_screen_center_position()
	await _walk([KEY_W], 60)
	var straight := spawn.distance_to(player.position)
	_check(absf(straight - player.speed) < 1.0, "W should move at walking speed")
	_check(camera.get_screen_center_position().y < initial_center.y, "Camera should follow")
	_check(room.activated == 1, "The north seal should count once")
	await _walk([KEY_D], 70)
	await _walk([KEY_DOWN], 25)
	_check(absf(player.position.y - 134.0) < 1.0, "Brazier should block from behind")
	_check(brazier.modulate.a < 0.5, "Occluding fire should fade")
	await _walk([KEY_LEFT], 70)
	_check(brazier.modulate.a == 1.0, "Clearing the fire should restore it")
	await _walk([KEY_UP], 60)
	_check(absf(player.position.y - 71.0) < 1.0, "North wall should block")
	_check(_camera_inside(camera, room), "Camera should stop at the north wall")
	await _walk([KEY_S], 80)
	_check(room.activated == 1, "Repeated contact must not count twice")
	var origin := player.position
	await _walk([KEY_S, KEY_D], 60)
	var diagonal := origin.distance_to(player.position)
	print("One second straight / diagonal: %.2f / %.2f px" % [straight, diagonal])
	_check(absf(diagonal - straight) < straight * 0.05, "Diagonal speed differs by over 5%")
	var stopped := player.position
	await _walk([], 6)
	_check(player.position.is_equal_approx(stopped), "Key release should stop movement")
	_check(player.get_node("Warrior").frame_coords.x == 0, "Idle animation should reset")
	await _walk([KEY_W, KEY_A], 60)
	await _walk([KEY_RIGHT], 70)
	await _walk([KEY_UP], 60)
	_check(absf(player.position.y - 170.0) < 1.0, "Brazier should block from the front")
	await _walk([KEY_DOWN], 90)
	_check(absf(player.position.y - 274.0) < 1.0, "South-east brazier should block")
	await _walk([KEY_A], 70)
	await _walk([KEY_DOWN], 60)
	_check(absf(player.position.y - 369.0) < 1.0, "South wall should block")
	await _walk([KEY_LEFT], 200)
	_check(absf(player.position.x - 35.0) < 1.0, "West wall should block")
	_check(_camera_inside(camera, room), "Camera should stop in the south-west corner")
	await _walk([KEY_W], 42)
	await _walk([KEY_D], 30)
	_check(room.activated == 2, "West seal should be reachable")
	await _walk([KEY_W], 45)
	_check(absf(player.position.y - 251.5) < 1.0, "Sarcophagus should block")
	await _walk([KEY_S], 75)
	await _walk([KEY_D], 290)
	_check(absf(player.position.x - 605.0) < 1.0, "East wall should block")
	_check(_camera_inside(camera, room), "Camera should stop in the south-east corner")
	await _walk([KEY_UP], 42)
	await _walk([KEY_A], 30)
	_check(room.activated == 3 and "3 / 3" in objective.text, "Three seals should complete the visit")


func _camera_inside(camera: Camera2D, room: Node2D) -> bool:
	var half_view := root.get_visible_rect().size / camera.zoom / 2.0
	var center := camera.get_screen_center_position()
	var view := Rect2(center - half_view, half_view * 2.0)
	var bounds := Rect2(Vector2.ZERO, room.get_node("Hall").texture.get_size())
	return bounds.grow(0.1).encloses(view)
