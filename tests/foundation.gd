extends "res://tests/game_test.gd"


func _run() -> void:
	var scene := preload("res://scenes/world/foundation_room.tscn")
	var room := scene.instantiate()
	root.add_child(room)
	await _check_room(room)
	room.queue_free()
	await process_frame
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
